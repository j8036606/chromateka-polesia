set -e
cd ~/chromateka-polesia
mkdir -p public/assets

cat > public/assets/opsdata.js <<'EOF'
const KEY='chroma.ops.v2';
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
const B=[
['2611-001','2026-11-01',0,6,'light','Пудра 021',180,0.42,6.9,4.5,4.5,'ok',0,0],
['2611-002','2026-11-02',0,10,'medium','Индиго 214',200,0.68,6.8,4.5,4.0,'ok',1,0],
['2611-003','2026-11-03',1,10,'medium','Бирюза 108',340,1.34,7.4,3.5,3.0,'rework',2,1],
['2611-004','2026-11-04',2,12,'dark','Графит 900',260,0.74,6.7,4.5,4.0,'ok',3,0],
['2611-005','2026-11-05',0,6,'light','Небо 117',175,0.51,7.0,4.5,4.5,'ok',4,0],
['2611-006','2026-11-07',0,12,'dark','Мадер 322',210,1.62,8.1,3.0,2.5,'redye',5,2],
['2611-007','2026-11-08',1,10,'medium','Олива 233',355,0.83,6.9,4.0,4.0,'ok',0,0],
['2611-008','2026-11-09',2,10,'medium','Терракота 355',245,0.59,6.8,4.5,4.0,'ok',1,0],
['2611-009','2026-11-11',0,14,'black','Чёрный 999',220,0.92,7.1,4.0,3.5,'ok',2,0],
['2611-010','2026-11-12',0,10,'medium','Индиго 214',198,1.18,7.6,3.5,3.0,'rework',3,1],
['2611-011','2026-11-14',1,6,'light','Пудра 021',330,0.38,6.9,5.0,4.5,'ok',4,0],
['2611-012','2026-11-15',2,12,'dark','Графит 900',255,0.66,6.8,4.5,4.0,'ok',5,0],
['2611-013','2026-11-17',0,12,'dark','Мадер 322',205,0.71,6.7,4.5,4.0,'ok',0,0],
['2611-014','2026-11-19',0,10,'medium','Бирюза 108',200,0.48,6.9,4.5,4.5,'ok',1,0],
['2611-015','2026-11-21',1,12,'dark','Олива 233',360,1.45,7.9,3.0,3.0,'redye',2,2],
['2611-016','2026-11-23',2,6,'light','Небо 117',240,0.44,7.0,4.5,4.5,'ok',3,0],
['2611-017','2026-11-25',0,14,'black','Чёрный 999',225,0.88,7.2,4.0,3.5,'ok',4,0],
['2611-018','2026-11-27',0,10,'medium','Терракота 355',195,0.57,6.8,4.5,4.0,'ok',5,0],
['2611-019','2026-11-29',1,10,'medium','Индиго 214',345,0.79,6.9,4.0,4.0,'ok',0,0],
['2611-020','2026-12-01',2,12,'dark','Графит 900',250,0.63,6.7,4.5,4.0,'ok',1,0],
['2612-021','2026-12-02',0,6,'light','Пудра 021',182,0.35,6.9,5.0,4.5,'ok',2,0],
['2612-022','2026-12-03',0,12,'dark','Мадер 322',208,0.94,7.3,4.0,3.5,'rework',3,1],
['2612-023','2026-12-04',1,10,'medium','Бирюза 108',350,0.61,6.8,4.5,4.0,'ok',4,0],
['2612-024','2026-12-05',0,10,'medium','Олива 233',200,0.00,0.0,0.0,0.0,'run',5,0]];
const COST={light:4.6,medium:6.2,dark:8.1,black:9.4};
function mkBatch(r){const[id,date,mi,program,tone,shade,load,dE,pH,wash,rub,status,oi,reworks]=r;const m=MACHINES[mi];
 return{id:'П-'+id,date,machine:m.id,program,tone,shade,load,volume:m.vol,dE,pH,wash,rub,status,operator:OPERATORS[oi],reworks,
  water:+(load*8/1000*6).toFixed(2),steam:Math.round(load*1.35),cost:Math.round(load*COST[tone]+reworks*load*1.8),
  lot:'D-'+(2400+mi*7+program),note:status==='ok'?'':status==='run'?'Партия в работе, контроль после сушки':'Требуется разбор причины'};}
const D=[
['Б-001','П-2611-003','Разнотон','major','Отклонение дозы','Пересчёт навесок, повторная вытяжка',0,'wip',42,260,'2026-11-03'],
['Б-002','П-2611-006','Плохая устойчивость','crit','Мыловка ниже 95 °C','Двойная мыловка 98 °C, повторный тест ISO 105-C06',5,'closed',210,1700,'2026-11-05'],
['Б-003','П-2611-006','Пятна/осадок','major','Щёлочь в красильной ванне','Перевод щёлочи на свежую воду',5,'closed',0,0,'2026-11-05'],
['Б-004','П-2611-010','Неравномерность','major','Быстрый ввод щёлочи','Линейное дозирование 24 мин',3,'closed',24,150,'2026-11-12'],
['Б-005','П-2611-015','Полосы','crit','Низкая циркуляция','Насос 80 %, проверка перепада, перемотка',2,'wip',96,780,'2026-11-21'],
['Б-006','П-2611-015','Плохая устойчивость','major','Короткая фиксация','Фиксация 60 мин, pH 12,0',2,'open',60,480,'2026-11-22'],
['Б-007','П-2612-022','Разнотон','minor','Жёсткая вода','Секвестрант 1,5 г/л, контроль воды',3,'open',18,110,'2026-12-03'],
['Б-008','П-2611-003','Жёсткость','minor','Частичный слив','Полные сливы перед нейтрализацией',2,'closed',0,0,'2026-11-04'],
['Б-009','П-2611-015','Деформация бобин','major','Плотность намотки','Плотность 0,40 г/см³, реверс 4/6',1,'closed',12,90,'2026-11-23'],
['Б-010','П-2611-010','Метамерия','minor','Несвежий раствор','Замена комбинации, проверка D65/TL84/A',4,'closed',0,0,'2026-11-13']];
function mkDefect(r){const[id,batch,type,sev,cause,action,oi,status,lossKg,lossCost,date]=r;return{id,batch,type,sev,cause,action,owner:OPERATORS[oi],status,lossKg,lossCost,date};}
const S=[
['Соль NaCl','Электролиты','кг',4200,1500,8000,'S-2611','2027-06-30','Солигорск-Хим',0.42,'А-1','—'],
['Глауберова соль','Электролиты','кг',900,300,2000,'G-2610','2027-05-31','Солигорск-Хим',0.38,'А-1','—'],
['Сода кальцинированная','Щёлочи','кг',860,400,1600,'К-2611','2027-03-31','Химпром-Гродно',1.15,'Б-2','Раздражающее'],
['Каустик 50 %','Щёлочи','кг',320,150,700,'Н-2611','2027-02-28','Химпром-Гродно',2.30,'Б-2','Едкое'],
['Уксус 80 %','Кислоты','кг',240,120,600,'У-2611','2027-01-31','Реахим-Минск',2.85,'Б-1','Едкое'],
['Перекись 35 %','Прочее','кг',180,100,400,'П-2610','2026-12-20','Реахим-Минск',1.90,'Б-1','Окислитель'],
['Смачиватель','ПАВ','кг',95,60,240,'СМ-2611','2027-08-31','OBEM SpA',6.40,'А-2','—'],
['Пеногаситель','ПАВ','кг',38,25,120,'ПГ-2610','2027-04-30','OBEM SpA',9.10,'А-2','—'],
['Мыловочный агент','ПАВ','кг',140,80,320,'МА-2611','2027-07-31','Bellini Chem',7.25,'А-2','—'],
['Секвестрант','Прочее','кг',62,40,180,'СК-2611','2027-05-31','Bellini Chem',8.60,'А-2','—'],
['Краситель Индиго 214','Красители','кг',18.4,10,60,'И-2411','2028-01-31','Bellini Chem',96.0,'В-климат','Пылит'],
['Краситель Мадер 322','Красители','кг',6.2,8,50,'М-2410','2027-11-30','Bellini Chem',104.0,'В-климат','Пылит'],
['Краситель Янтарь 041','Красители','кг',12.8,6,40,'Я-2411','2027-12-31','Bellini Chem',88.5,'В-климат','Пылит'],
['Краситель Чёрный 999','Красители','кг',44,20,120,'Ч-2411','2028-02-28','Bellini Chem',72.0,'В-климат','Пылит']];
function mkStock(r,i){const[name,cat,unit,qty,min,max,lot,expiry,supplier,price,loc,hazard]=r;return{id:'X'+String(i+1).padStart(3,'0'),name,cat,unit,qty,min,max,lot,expiry,supplier,price,loc,hazard};}
const MV=[['2026-11-02','X001','Приход',2000,'Накладная 118','','Мискевич И.П.'],['2026-11-03','X003','Приход',400,'Накладная 119','','Гаврилюк С.Н.'],['2026-11-05','X012','Расход',4.2,'Партия П-2611-006','Мадер 322','Лукашевич Д.А.'],['2026-11-08','X001','Расход',128,'Партия П-2611-007','','Пинчук В.М.'],['2026-11-12','X004','Расход',12,'Партия П-2611-010','','Ярмолич А.С.'],['2026-11-15','X011','Расход',3.6,'Партия П-2611-012','','Демидович Н.Н.'],['2026-11-20','X009','Приход',60,'Накладная 124','','Мискевич И.П.'],['2026-11-24','X005','Расход',9.6,'Партия П-2611-017','','Гаврилюк С.Н.'],['2026-11-28','X012','Расход',2.4,'Партия П-2611-019','','Лукашевич Д.А.'],['2026-12-01','X006','Списание',12,'Истёк срок годности','Перекись','Пинчук В.М.'],['2026-12-03','X002','Расход',96,'Партия П-2612-022','','Ярмолич А.С.'],['2026-12-04','X010','Приход',40,'Накладная 131','','Демидович Н.Н.']];
export function seed(){return{batches:B.map(mkBatch),defects:D.map(mkDefect),stock:S.map(mkStock),moves:MV.map((m,i)=>({id:'M'+(i+1),date:m[0],item:m[1],type:m[2],qty:m[3],doc:m[4],note:m[5],user:m[6]})),views:{batches:[],defects:[],stock:[]}};}
function load(){try{const v=JSON.parse(localStorage.getItem(KEY));if(v&&v.batches&&v.stock)return v;}catch{}const s=seed();localStorage.setItem(KEY,JSON.stringify(s));return s;}
export const DB=load();
export function save(){localStorage.setItem(KEY,JSON.stringify(DB));}
export function reseed(){Object.assign(DB,seed());save();}
export function randomize(){const s=seed();const R=(a,b)=>a+Math.random()*(b-a);
 s.batches.forEach(b=>{if(b.status==='run')return;b.load=Math.round(R(160,360));b.dE=+(R(0.2,1.7)).toFixed(2);b.pH=+(R(6.5,8.2)).toFixed(1);
  b.status=b.dE>1.4?'redye':b.dE>1.0?'rework':'ok';b.reworks=b.status==='redye'?2:b.status==='rework'?1:0;
  b.wash=b.status==='ok'?4.5:3.5;b.rub=b.status==='ok'?4:3;b.water=+(b.load*8/1000*6).toFixed(2);b.steam=Math.round(b.load*1.35);
  b.cost=Math.round(b.load*COST[b.tone]+b.reworks*b.load*1.8);});
 s.stock.forEach(x=>{x.qty=+(x.qty*R(0.35,1.25)).toFixed(1);});
 Object.assign(DB,s);save();}
const stack=[];
export function snap(label){stack.push({label,json:JSON.stringify(DB)});if(stack.length>25)stack.shift();}
export function undo(){const s=stack.pop();if(!s)return null;Object.assign(DB,JSON.parse(s.json));save();return s.label;}
export function canUndo(){return stack.length>0;}
export const uid=p=>p+Date.now().toString(36).slice(-5).toUpperCase();
export const DOSES={6:{salt:15,soda:8,caustic:0,acid:1,soap:2,wetting:.8,defoamer:.3,sequest:1,dye:.5},10:{salt:40,soda:12,caustic:1.5,acid:1,soap:2,wetting:.8,defoamer:.3,sequest:1,dye:2},12:{salt:70,soda:18,caustic:2.5,acid:1.2,soap:2.5,wetting:1,defoamer:.4,sequest:1.5,dye:4},14:{salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,wetting:1,defoamer:.5,sequest:2,dye:8}};
export const NEEDMAP=[['salt','Соль NaCl',1],['soda','Сода кальцинированная',1],['caustic','Каустик 50 %',2],['acid','Уксус 80 %',1],['soap','Мыловочный агент',1],['wetting','Смачиватель',1],['defoamer','Пеногаситель',1],['sequest','Секвестрант',1]];
export function metrics(bs,target){
 const done=bs.filter(b=>b.status!=='run'),n=done.length||1;
 const rft=done.filter(b=>b.reworks===0&&b.status==='ok').length;
 const week={};done.forEach(b=>{const d=new Date(b.date);const k='W'+Math.ceil(((d-new Date(d.getFullYear(),0,1))/864e5+1)/7);(week[k]=week[k]||{t:0,f:0,r:0});week[k].t++;if(b.reworks===0&&b.status==='ok')week[k].f++;else week[k].r++;});
 const by=(key)=>{const m={};done.forEach(b=>{const k=b[key];(m[k]=m[k]||{t:0,f:0,cost:0,load:0});m[k].t++;if(b.reworks===0&&b.status==='ok')m[k].f++;m[k].cost+=b.cost;m[k].load+=b.load;});return Object.entries(m).map(([k,v])=>({k,...v,pct:Math.round(v.f/v.t*100)})).sort((a,b)=>b.t-a.t);};
 const load=done.reduce((s,b)=>s+b.load,0)||1;
 return{total:done.length,rft,rftPct:Math.round(rft/n*100),target,gap:Math.round(rft/n*100)-target,
  rework:done.filter(b=>b.status==='rework').length,redye:done.filter(b=>b.status==='redye').length,running:bs.filter(b=>b.status==='run').length,
  dE:+(done.reduce((s,b)=>s+b.dE,0)/n).toFixed(2),wash:+(done.reduce((s,b)=>s+b.wash,0)/n).toFixed(1),
  costKg:+(done.reduce((s,b)=>s+b.cost,0)/load).toFixed(2),waterKg:+(done.reduce((s,b)=>s+b.water*1000,0)/load).toFixed(1),steamKg:+(done.reduce((s,b)=>s+b.steam,0)/load).toFixed(2),
  loss:DB.defects.reduce((s,d)=>s+d.lossCost,0),lossKg:DB.defects.reduce((s,d)=>s+d.lossKg,0),
  weeks:Object.entries(week).sort().map(([k,v])=>({k,rft:Math.round(v.f/v.t*100),rework:Math.round(v.r/v.t*100),n:v.t})),
  byMachine:by('machine'),byTone:by('tone'),byOperator:by('operator')};}
export function pareto(){const m={};DB.defects.forEach(d=>{m[d.type]=(m[d.type]||0)+1;});const a=Object.entries(m).sort((x,y)=>y[1]-x[1]);const tot=a.reduce((s,x)=>s+x[1],0)||1;let c=0;return a.map(([k,v])=>{c+=v;return{k,v,cum:Math.round(c/tot*100)};});}
EOF

cat > public/assets/opscharts.js <<'EOF'
export const HUES=['#0e9aa7','#e8a020','#c22f4c','#7fb069','#1f6fb2','#b0348c','#5a6b9e','#d33a52'];
const DEFS='<defs><pattern id="hx" width="7" height="7" patternTransform="rotate(45)" patternUnits="userSpaceOnUse"><line x1="0" y1="0" x2="0" y2="7" stroke="#ffffff66" stroke-width="2.5"/></pattern><linearGradient id="tg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#232d7a"/><stop offset="1" stop-color="#0e9aa7"/></linearGradient><linearGradient id="ag" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0e9aa755"/><stop offset="1" stop-color="#0e9aa700"/></linearGradient></defs>';
const pol=(c,r,a)=>[c[0]+r*Math.cos(a*Math.PI/180),c[1]+r*Math.sin(a*Math.PI/180)];
const arc=(c,r,a0,a1)=>{const[x0,y0]=pol(c,r,a0),[x1,y1]=pol(c,r,a1);return 'M'+x0+' '+y0+' A'+r+' '+r+' 0 '+((a1-a0)>180?1:0)+' 1 '+x1+' '+y1;};
export function gauge(pct,target,accent){const c=[130,120],r=92,a0=150,a1=390,ae=a0+240*Math.min(100,Math.max(0,pct))/100,at=a0+240*target/100;
 const[t0x,t0y]=pol(c,r+13,at),[t1x,t1y]=pol(c,r-13,at);
 return '<svg viewBox="0 0 260 200" class="chart gauge" role="img" aria-label="RFT '+pct+' процентов">'+DEFS
 +'<path d="'+arc(c,r,a0,a1)+'" stroke="#ffffff1a" stroke-width="20" fill="none" stroke-linecap="round"/>'
 +'<path d="'+arc(c,r,a0,Math.max(a0+0.1,ae))+'" stroke="'+accent+'" stroke-width="20" fill="none" stroke-linecap="round"/>'
 +'<line x1="'+t0x+'" y1="'+t0y+'" x2="'+t1x+'" y2="'+t1y+'" stroke="#e8a020" stroke-width="4"/>'
 +'<text x="130" y="118" font-size="46" font-weight="700" fill="#fff" text-anchor="middle">'+pct+'%</text>'
 +'<text x="130" y="144" font-size="13" fill="#b9bfe4" text-anchor="middle">right-first-time</text>'
 +'<text x="130" y="170" font-size="12" fill="#e8a020" text-anchor="middle">цель '+target+'% · '+(pct-target>=0?'+':'')+(pct-target)+' п.п.</text></svg>';}
export function trend(ws){if(!ws.length)return '<p class="muted">Нет данных за период</p>';
 const W=720,H=230,L=42,R=14,T=18,Bm=34,n=ws.length;
 const sx=i=>L+(n===1?0:i/(n-1)*(W-L-R)),sy=v=>T+(1-v/100)*(H-T-Bm);
 let g='';for(let y=0;y<=100;y+=25)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff14"/><text x="'+(L-6)+'" y="'+(sy(y)+4)+'" font-size="10" fill="#b9bfe4" text-anchor="end">'+y+'%</text>';
 const p1=ws.map((w,i)=>sx(i)+','+sy(w.rft)).join(' '),p2=ws.map((w,i)=>sx(i)+','+sy(w.rework)).join(' ');
 let pts='';ws.forEach((w,i)=>{pts+='<circle cx="'+sx(i)+'" cy="'+sy(w.rft)+'" r="4" fill="'+HUES[0]+'"/><text x="'+sx(i)+'" y="'+(sy(w.rft)-10)+'" font-size="10" fill="#eef0ff" text-anchor="middle">'+w.rft+'</text><circle cx="'+sx(i)+'" cy="'+sy(w.rework)+'" r="3.5" fill="'+HUES[2]+'"/><text x="'+sx(i)+'" y="'+(H-12)+'" font-size="9" fill="#b9bfe4" text-anchor="middle">'+w.k+'</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Тренд RFT по неделям">'+DEFS+g
 +'<polygon points="'+L+','+sy(0)+' '+p1+' '+sx(n-1)+','+sy(0)+'" fill="url(#ag)"/>'
 +'<polyline points="'+p1+'" fill="none" stroke="'+HUES[0]+'" stroke-width="3"/>'
 +'<polyline points="'+p2+'" fill="none" stroke="'+HUES[2]+'" stroke-width="2.5" stroke-dasharray="7 5"/>'+pts+'</svg>';}
export function paretoSVG(items){if(!items.length)return '<p class="muted">Дефектов нет</p>';
 const W=720,H=250,L=40,R=40,T=18,Bm=64,max=Math.max(...items.map(i=>i.v)),bw=(W-L-R)/items.length;
 let g='';items.forEach((it,i)=>{const h=(it.v/max)*(H-T-Bm),x=L+i*bw+bw*.16,y=H-Bm-h;
  g+='<rect x="'+x+'" y="'+y+'" width="'+bw*.68+'" height="'+h+'" rx="4" fill="'+HUES[i%8]+'"/>'
  +(i%2?'<rect x="'+x+'" y="'+y+'" width="'+bw*.68+'" height="'+h+'" rx="4" fill="url(#hx)"/>':'')
  +'<text x="'+(x+bw*.34)+'" y="'+(y-6)+'" font-size="11" fill="#fff" text-anchor="middle">'+it.v+'</text>'
  +'<text x="'+(x+bw*.34)+'" y="'+(H-Bm+16)+'" font-size="9.5" fill="#b9bfe4" text-anchor="middle">'+it.k.slice(0,13)+'</text>'
  +'<text x="'+(x+bw*.34)+'" y="'+(H-Bm+30)+'" font-size="9" fill="#8f97c9" text-anchor="middle">'+it.cum+'%</text>';});
 const cp=items.map((it,i)=>(L+i*bw+bw*.5)+','+(T+(1-it.cum/100)*(H-T-Bm))).join(' ');
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Парето дефектов">'+DEFS
 +'<line x1="'+L+'" y1="'+(T+.2*(H-T-Bm))+'" x2="'+(W-R)+'" y2="'+(T+.2*(H-T-Bm))+'" stroke="#e8a020" stroke-dasharray="6 4"/><text x="'+(W-R)+'" y="'+(T+.2*(H-T-Bm)-5)+'" font-size="10" fill="#e8a020" text-anchor="end">80 %</text>'
 +g+'<polyline points="'+cp+'" fill="none" stroke="#e8a020" stroke-width="2.5"/></svg>';}
export function hist(bs){const bins=[0,.5,.8,1,1.5,2,99],lab=['<0,5','0,5–0,8','0,8–1,0','1,0–1,5','1,5–2,0','>2,0'],c=[0,0,0,0,0,0];
 bs.filter(b=>b.status!=='run').forEach(b=>{for(let i=0;i<6;i++)if(b.dE>=bins[i]&&b.dE<bins[i+1]){c[i]++;break;}});
 const W=720,H=200,L=40,R=14,T=18,Bm=42,max=Math.max(...c,1),bw=(W-L-R)/6;
 let g='';c.forEach((v,i)=>{const h=v/max*(H-T-Bm),x=L+i*bw+bw*.15,y=H-Bm-h;
  g+='<rect x="'+x+'" y="'+y+'" width="'+bw*.7+'" height="'+h+'" rx="4" fill="'+(i<3?HUES[3]:i<4?HUES[1]:HUES[2])+'"/>'+(i%2?'<rect x="'+x+'" y="'+y+'" width="'+bw*.7+'" height="'+h+'" rx="4" fill="url(#hx)"/>':'')
  +'<text x="'+(x+bw*.35)+'" y="'+(y-6)+'" font-size="11" fill="#fff" text-anchor="middle">'+v+'</text><text x="'+(x+bw*.35)+'" y="'+(H-16)+'" font-size="10" fill="#b9bfe4" text-anchor="middle">'+lab[i]+'</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Распределение ΔE">'+DEFS+g+'<text x="'+L+'" y="12" font-size="10" fill="#8f97c9">ΔE2000 · допуск ≤ 1,0</text></svg>';}
export function hbars(items,unit){if(!items.length)return '<p class="muted">Нет данных</p>';
 const W=720,rh=32,H=items.length*rh+16,max=Math.max(...items.map(i=>i.pct),100);
 let g='';items.forEach((it,i)=>{const w=it.pct/max*(W-300),y=i*rh+10;
  g+='<text x="0" y="'+(y+14)+'" font-size="12" fill="#b9bfe4">'+it.k+'</text><rect x="200" y="'+y+'" width="'+w+'" height="20" rx="5" fill="'+HUES[i%8]+'"/>'+(i%2?'<rect x="200" y="'+y+'" width="'+w+'" height="20" rx="5" fill="url(#hx)"/>':'')
  +'<text x="'+(206+w)+'" y="'+(y+15)+'" font-size="12" fill="#eef0ff">'+it.pct+unit+' · '+it.t+' парт.</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Разрез по '+unit+'">'+DEFS+g+'</svg>';}
export function donut(items){const tot=items.reduce((s,i)=>s+i.v,0)||1,r=72,C=2*Math.PI*r;let off=0,g='';
 items.forEach((it,i)=>{const len=it.v/tot*C;g+='<circle cx="110" cy="110" r="'+r+'" fill="none" stroke="'+HUES[i%8]+'" stroke-width="26" stroke-dasharray="'+len+' '+(C-len)+'" stroke-dashoffset="'+(-off)+'" transform="rotate(-90 110 110)"/>';off+=len;});
 return '<svg viewBox="0 0 220 220" class="chart donut" role="img" aria-label="Структура склада">'+DEFS+g+'<text x="110" y="106" font-size="20" font-weight="700" fill="#fff" text-anchor="middle">'+Math.round(tot).toLocaleString('ru-RU')+'</text><text x="110" y="128" font-size="11" fill="#b9bfe4" text-anchor="middle">BYN на складе</text></svg>';}
export function spark(vals){if(!vals.length)return '';const W=90,H=24,max=Math.max(...vals,1),min=Math.min(...vals,0);
 const p=vals.map((v,i)=>(i/(vals.length-1||1)*W)+','+(H-(v-min)/((max-min)||1)*H)).join(' ');
 return '<svg viewBox="0 0 '+W+' '+H+'" class="spark" aria-hidden="true"><polyline points="'+p+'" fill="none" stroke="#0e9aa7" stroke-width="2"/></svg>';}
EOF

cat > public/assets/ops.js <<'EOF'
import {DB,save,snap,uid,MACHINES,OPERATORS,TONES,STATUS,DSTATUS,SEV,DTYPES,CAUSES,CATS,UNITS,metrics,pareto,DOSES,NEEDMAP} from './opsdata.js';
import {gauge,trend,paretoSVG,hist,hbars,donut,HUES} from './opscharts.js';
const esc=s=>String(s??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const opt=(o,v)=>Object.entries(o).map(([k,t])=>'<option value="'+k+'"'+(k===v?' selected':'')+'>'+esc(t)+'</option>').join('');
const list=(a,v)=>a.map(x=>'<option value="'+esc(x)+'"'+(x===v?' selected':'')+'>'+esc(x)+'</option>').join('');
const days=d=>Math.round((new Date(d)-new Date('2026-12-05'))/864e5);
const money=n=>Math.round(n).toLocaleString('ru-RU')+' BYN';
export function filterRows(tab,ui){
 let rows=tab==='batches'?DB.batches.slice():tab==='defects'?DB.defects.slice():DB.stock.slice();
 const cut={'7':7,'30':30,'90':90,'all':9999}[ui.period]||9999;
 if(tab!=='stock')rows=rows.filter(r=>days(r.date)>=-cut);
 if(ui.q){const q=ui.q.toLowerCase();rows=rows.filter(r=>JSON.stringify(r).toLowerCase().includes(q));}
 if(ui.machine&&tab==='batches')rows=rows.filter(r=>r.machine===ui.machine);
 if(ui.machine&&tab==='defects')rows=rows.filter(r=>{const b=DB.batches.find(x=>x.id===r.batch);return b&&b.machine===ui.machine;});
 if(ui.status){if(tab==='batches')rows=rows.filter(r=>r.status===ui.status);if(tab==='defects')rows=rows.filter(r=>r.status===ui.status);if(tab==='stock')rows=rows.filter(r=>r.cat===ui.status);}
 if(ui.problem){if(tab==='batches')rows=rows.filter(r=>r.status!=='ok');if(tab==='defects')rows=rows.filter(r=>r.status!=='closed');if(tab==='stock')rows=rows.filter(r=>r.qty<r.min||days(r.expiry)<45);}
 const[a,dir]=ui.sort.split('-');const s=dir==='asc'?1:-1;
 if(ui.sort!=='manual')rows.sort((x,y)=>{const gv=r=>a==='date'?r.date:a==='load'?r.load:a==='dE'?r.dE:a==='qty'?r.qty:a==='value'?r.qty*r.price:a==='loss'?r.lossCost:a==='exp'?r.expiry:a==='id'?r.id:r.date;const A=gv(x),B=gv(y);return (A>B?1:A<B?-1:0)*s;});
 return rows;}
function chips(tab,ui){const v=DB.views[tab]||[];
 return '<div class="views"><span class="vlabel">Виды:</span>'+v.map((x,i)=>'<button class="chip" data-act="view:apply:'+tab+':'+i+'">'+esc(x.name)+'</button><button class="chip x" data-act="view:del:'+tab+':'+i+'" aria-label="Удалить вид">×</button>').join('')
 +'<input class="vname" data-f="vname" placeholder="имя вида" maxlength="18"><button class="chip add" data-act="view:save:'+tab+'">+ сохранить</button></div>';}
function bulkbar(tab,n){if(!n)return '';
 const acts=tab==='batches'?'<button class="btn sm" data-act="bulk:batches:ok">Годна</button><button class="btn sm" data-act="bulk:batches:redye">В перекрас</button>':tab==='defects'?'<button class="btn sm" data-act="bulk:defects:closed">Закрыть</button><button class="btn sm" data-act="bulk:defects:wip">В работу</button>':'<button class="btn sm" data-act="bulk:stock:order">В заявку</button>';
 return '<div class="bulkbar"><b>'+n+'</b> выбрано '+acts+'<button class="btn sm danger" data-act="bulk:'+tab+':del">Удалить</button><button class="btn sm ghost" data-act="bulk:'+tab+':clear">Снять</button></div>';}
export function renderBatches(ctx){const{ui,sel}=ctx,rows=filterRows('batches',ui),m=metrics(rows,ui.target);
 const head='<tr><th class="ck"><input type="checkbox" data-act="selall:batches"'+(rows.length&&rows.every(r=>sel.has(r.id))?' checked':'')+' aria-label="Выбрать все"></th><th></th><th>Партия</th><th>Дата</th><th>Аппарат</th><th>Тон / оттенок</th><th>Загрузка</th><th>ΔE</th><th>pH</th><th>Статус</th><th>RFT</th></tr>';
 const body=rows.map(r=>'<tr draggable="true" data-drag="'+esc(r.id)+'" data-row="'+esc(r.id)+'" class="'+(sel.has(r.id)?'sel':'')+'">'
  +'<td class="ck"><input type="checkbox" data-act="sel:batches:'+esc(r.id)+'"'+(sel.has(r.id)?' checked':'')+' aria-label="Выбрать"></td>'
  +'<td class="dh" title="Перетащите для сортировки">⠿</td>'
  +'<td><button class="link" data-act="open:batches:'+esc(r.id)+'">'+esc(r.id)+'</button></td><td>'+esc(r.date)+'</td><td>'+esc(r.machine)+'</td>'
  +'<td><span class="tone t-'+r.tone+'">'+TONES[r.tone]+'</span> '+esc(r.shade)+'</td><td>'+r.load+' кг</td>'
  +'<td><span class="de '+(r.dE<=0.8?'good':r.dE<=1?'mid':'bad')+'">'+r.dE.toFixed(2)+'</span></td><td>'+(r.pH||'—')+'</td>'
  +'<td><span class="st s-'+r.status+'">'+STATUS[r.status]+'</span></td><td>'+(r.reworks===0&&r.status==='ok'?'✓':'✗ '+r.reworks)+'</td></tr>').join('');
 return '<h1>Журнал партий</h1><div class="kpis"><div class="kpi"><b>'+m.total+'</b><span>партий</span></div><div class="kpi ok"><b>'+m.rftPct+'%</b><span>RFT</span></div><div class="kpi warn"><b>'+m.rework+'</b><span>доработок</span></div><div class="kpi err"><b>'+m.redye+'</b><span>перекрасов</span></div><div class="kpi"><b>'+m.running+'</b><span>в работе</span></div></div>'
 +'<div class="row"><button class="btn" data-act="new:batches">+ Партия</button><button class="btn ghost" data-act="export:batches">Экспорт CSV</button><span class="muted">Перетаскивайте строки за ⠿ для ручного порядка</span></div>'
 +chips('batches',ui)+bulkbar('batches',sel.size)
 +'<div class="tablewrap"><table class="wide grid-t"><thead>'+head+'</thead><tbody>'+(body||'<tr><td colspan="11">Ничего не найдено</td></tr>')+'</tbody></table></div>';}
export function renderDefects(ctx){const{ui,sel}=ctx,rows=filterRows('defects',ui);
 const cols=['open','wip','closed'].map(st=>{const items=rows.filter(r=>r.status===st);
  return '<div class="kcol" data-drop="'+st+'"><h3>'+DSTATUS[st]+' <span class="cnt">'+items.length+'</span></h3>'
  +items.map(r=>'<article class="kcard sev-'+r.sev+'" draggable="true" data-drag="'+esc(r.id)+'" data-row="'+esc(r.id)+'">'
   +'<div class="khead"><input type="checkbox" data-act="sel:defects:'+esc(r.id)+'"'+(sel.has(r.id)?' checked':'')+' aria-label="Выбрать"><button class="link" data-act="open:defects:'+esc(r.id)+'">'+esc(r.id)+'</button><span class="sev">'+SEV[r.sev]+'</span></div>'
   +'<b>'+esc(r.type)+'</b><p class="muted">'+esc(r.batch)+' · '+esc(r.cause)+'</p>'
   +'<p class="kloss">Потери: '+r.lossKg+' кг · '+money(r.lossCost)+'</p>'
   +'<select class="mini" data-act="status:defects:'+esc(r.id)+'" aria-label="Статус">'+opt(DSTATUS,r.status)+'</select></article>').join('')
  +'</div>';}).join('');
 const loss=rows.reduce((s,r)=>s+r.lossCost,0);
 return '<h1>Брак и перекрасы</h1><div class="kpis"><div class="kpi err"><b>'+rows.length+'</b><span>записей</span></div><div class="kpi warn"><b>'+money(loss)+'</b><span>потери</span></div><div class="kpi"><b>'+rows.reduce((s,r)=>s+r.lossKg,0)+' кг</b><span>материала</span></div><div class="kpi ok"><b>'+rows.filter(r=>r.status==='closed').length+'</b><span>закрыто</span></div></div>'
 +'<div class="row"><button class="btn" data-act="new:defects">+ Дефект</button><button class="btn ghost" data-act="export:defects">Экспорт CSV</button><span class="muted">Перетащите карточку между колонками</span></div>'
 +chips('defects',ui)+bulkbar('defects',sel.size)+'<div class="kanban">'+cols+'</div>'
 +'<h2>Парето причин</h2>'+paretoSVG(pareto());}
export function renderStock(ctx){const{ui,sel}=ctx,rows=filterRows('stock',ui);
 const low=DB.stock.filter(x=>x.qty<x.min),exp=DB.stock.filter(x=>days(x.expiry)<45);
 const val=DB.stock.reduce((s,x)=>s+x.qty*x.price,0);
 const cats=CATS.map(c=>({k:c,v:DB.stock.filter(x=>x.cat===c).reduce((s,x)=>s+x.qty*x.price,0)})).filter(x=>x.v>0);
 const body=rows.map(r=>{const pct=Math.min(100,r.qty/r.max*100),d=days(r.expiry);
  return '<tr data-row="'+esc(r.id)+'" class="'+(sel.has(r.id)?'sel':'')+(r.qty<r.min?' low':'')+'">'
  +'<td class="ck"><input type="checkbox" data-act="sel:stock:'+esc(r.id)+'"'+(sel.has(r.id)?' checked':'')+' aria-label="Выбрать"></td>'
  +'<td><button class="link" data-act="open:stock:'+esc(r.id)+'">'+esc(r.name)+'</button><br><small class="muted">'+esc(r.lot)+' · '+esc(r.loc)+'</small></td>'
  +'<td>'+esc(r.cat)+'</td><td class="qtycell"><b>'+r.qty+' '+r.unit+'</b><div class="bar"><i style="width:'+pct+'%"></i><u style="left:'+Math.min(100,r.min/r.max*100)+'%"></u></div><small class="muted">мин '+r.min+' · макс '+r.max+'</small></td>'
  +'<td>'+(r.qty<r.min?'<span class="st s-redye">Ниже минимума</span>':'<span class="st s-ok">Норма</span>')+'</td>'
  +'<td><span class="de '+(d<30?'bad':d<90?'mid':'good')+'">'+d+' дн</span><br><small class="muted">'+esc(r.expiry)+'</small></td>'
  +'<td>'+money(r.qty*r.price)+'</td><td>'+esc(r.hazard)+'</td>'
  +'<td><button class="btn sm" data-act="move:'+esc(r.id)+':in">Приход</button> <button class="btn sm ghost" data-act="move:'+esc(r.id)+':out">Расход</button></td></tr>';}).join('');
 return '<h1>Склад химикатов</h1><div class="kpis"><div class="kpi"><b>'+DB.stock.length+'</b><span>позиций</span></div><div class="kpi ok"><b>'+money(val)+'</b><span>стоимость</span></div><div class="kpi err"><b>'+low.length+'</b><span>ниже минимума</span></div><div class="kpi warn"><b>'+exp.length+'</b><span>срок &lt; 45 дн</span></div></div>'
 +'<div class="row"><button class="btn" data-act="new:stock">+ Позиция</button><button class="btn ghost" data-act="export:stock">Экспорт CSV</button><button class="btn ghost" data-act="consume">Расход по программе</button></div>'
 +chips('stock',ui)+bulkbar('stock',sel.size)
 +'<div class="tablewrap"><table class="wide grid-t"><thead><tr><th class="ck"></th><th>Наименование</th><th>Категория</th><th>Остаток</th><th>Статус</th><th>Срок</th><th>Сумма</th><th>Опасность</th><th>Движение</th></tr></thead><tbody>'+(body||'<tr><td colspan="9">Ничего не найдено</td></tr>')+'</tbody></table></div>'
 +'<div class="split"><div><h2>Структура запаса</h2>'+donut(cats)+'<div class="legend">'+cats.map((c,i)=>'<span><i style="background:'+HUES[i%8]+'"></i>'+esc(c.k)+'</span>').join('')+'</div></div>'
 +'<div><h2>Последние движения</h2><div class="tablewrap"><table><thead><tr><th>Дата</th><th>Позиция</th><th>Тип</th><th>Кол-во</th><th>Документ</th></tr></thead><tbody>'
 +DB.moves.slice(-10).reverse().map(m=>{const it=DB.stock.find(x=>x.id===m.item);return '<tr><td>'+esc(m.date)+'</td><td>'+esc(it?it.name:m.item)+'</td><td><span class="st '+(m.type==='Приход'?'s-ok':m.type==='Списание'?'s-redye':'s-run')+'">'+esc(m.type)+'</span></td><td>'+m.qty+'</td><td>'+esc(m.doc)+'</td></tr>';}).join('')
 +'</tbody></table></div></div></div>';}
export function renderKPI(ctx){const{ui}=ctx,rows=filterRows('batches',ui),m=metrics(rows,ui.target);
 const worst=rows.filter(b=>b.status!=='ok'&&b.status!=='run').sort((a,b)=>b.cost-a.cost).slice(0,6);
 return '<h1>KPI right-first-time</h1><div class="row"><button class="btn ghost" data-act="export:kpi">Экспорт отчёта</button><button class="btn ghost" data-act="print">Печать</button><span class="muted">Цель RFT меняется ползунком на панели управления</span></div>'
 +'<div class="split kpi-top"><div>'+gauge(m.rftPct,m.target,ui.accent)+'</div><div class="kpis col">'
 +'<div class="kpi '+(m.gap>=0?'ok':'err')+'"><b>'+(m.gap>=0?'+':'')+m.gap+' п.п.</b><span>к цели '+m.target+'%</span></div>'
 +'<div class="kpi"><b>'+m.dE+'</b><span>средний ΔE2000</span></div><div class="kpi"><b>'+m.wash+'</b><span>стирка, балл</span></div>'
 +'<div class="kpi"><b>'+m.costKg+'</b><span>BYN / кг</span></div><div class="kpi"><b>'+m.waterKg+'</b><span>л воды / кг</span></div>'
 +'<div class="kpi"><b>'+m.steamKg+'</b><span>кг пара / кг</span></div><div class="kpi err"><b>'+money(m.loss)+'</b><span>потери от брака</span></div></div></div>'
 +'<h2>Динамика по неделям</h2>'+trend(m.weeks)+'<div class="legend"><span><i style="background:'+HUES[0]+'"></i>RFT, %</span><span><i style="background:'+HUES[2]+'"></i>переработки, % (пунктир)</span></div>'
 +'<h2>Распределение ΔE</h2>'+hist(rows)
 +'<div class="split"><div><h2>По аппаратам</h2>'+hbars(m.byMachine,'%')+'</div><div><h2>По тонам</h2>'+hbars(m.byTone.map(x=>({...x,k:TONES[x.k]||x.k})),'%')+'</div></div>'
 +'<h2>По операторам</h2>'+hbars(m.byOperator,'%')
 +'<h2>Парето дефектов</h2>'+paretoSVG(pareto())
 +'<h2>Самые дорогие переработки</h2><div class="tablewrap"><table class="wide"><thead><tr><th>Партия</th><th>Оттенок</th><th>Статус</th><th>ΔE</th><th>Переработок</th><th>Себестоимость</th></tr></thead><tbody>'
 +(worst.map(b=>'<tr><td><button class="link" data-act="open:batches:'+esc(b.id)+'">'+esc(b.id)+'</button></td><td>'+esc(b.shade)+'</td><td><span class="st s-'+b.status+'">'+STATUS[b.status]+'</span></td><td>'+b.dE.toFixed(2)+'</td><td>'+b.reworks+'</td><td>'+money(b.cost)+'</td></tr>').join('')||'<tr><td colspan="6">Переработок нет — отличный период</td></tr>')
 +'</tbody></table></div>';}
const SCHEMA={
 batches:[['id','Партия','text'],['date','Дата','date'],['machine','Аппарат','sel:M'],['program','Программа','sel:P'],['tone','Тон','sel:T'],['shade','Оттенок','text'],['load','Загрузка, кг','number'],['dE','ΔE2000','step'],['pH','pH','step'],['wash','Стирка, балл','step'],['rub','Трение, балл','step'],['status','Статус','sel:S'],['operator','Оператор','sel:O'],['reworks','Переработок','number'],['note','Примечание','area']],
 defects:[['batch','Партия','sel:B'],['date','Дата','date'],['type','Дефект','sel:D'],['sev','Тяжесть','sel:V'],['cause','Причина','sel:C'],['action','Корректирующее действие','area'],['owner','Ответственный','sel:O'],['status','Статус','sel:W'],['lossKg','Потери, кг','number'],['lossCost','Потери, BYN','number']],
 stock:[['name','Наименование','text'],['cat','Категория','sel:K'],['unit','Ед.','sel:U'],['qty','Остаток','step'],['min','Минимум','number'],['max','Максимум','number'],['lot','Партия поставщика','text'],['expiry','Годен до','date'],['supplier','Поставщик','text'],['price','Цена за ед., BYN','step'],['loc','Зона хранения','text'],['hazard','Опасность','text']]};
function field(f,r){const[k,label,t]=f,v=r?r[k]:'';
 if(t==='area')return '<label>'+label+'<textarea data-f="'+k+'">'+esc(v)+'</textarea></label>';
 if(t.startsWith('sel:')){const m={M:Object.fromEntries(MACHINES.map(x=>[x.id,x.name])),P:{6:'6 · светлый',10:'10 · средний',12:'12 · тёмный',14:'14 · чёрный'},T:TONES,S:STATUS,O:Object.fromEntries(OPERATORS.map(x=>[x,x])),B:Object.fromEntries(DB.batches.map(x=>[x.id,x.id+' · '+x.shade])),D:Object.fromEntries(DTYPES.map(x=>[x,x])),V:SEV,C:Object.fromEntries(CAUSES.map(x=>[x,x])),W:DSTATUS,K:Object.fromEntries(CATS.map(x=>[x,x])),U:Object.fromEntries(UNITS.map(x=>[x,x]))}[t.slice(4)];
  const isObj=!Array.isArray(m);const html=Object.entries(m).map(([kk,tt])=>'<option value="'+esc(kk)+'"'+(String(v)===String(kk)?' selected':'')+'>'+esc(tt)+'</option>').join('');
  return '<label>'+label+'<select data-f="'+k+'">'+html+'</select></label>';}
 const type=t==='step'?'number':t,step=t==='step'?' step="0.01"':'';
 return '<label>'+label+'<input data-f="'+k+'" type="'+type+'"'+step+' value="'+esc(v)+'"></label>';}
export function drawerHTML(col,id){const r=id?DB[col].find(x=>x.id===id):null;
 const title=(col==='batches'?'Партия':col==='defects'?'Дефект':'Позиция склада')+(r?' · '+esc(r.id||r.name):' · новая запись');
 let extra='';
 if(col==='batches'&&r){const ds=DB.defects.filter(d=>d.batch===r.id);
  extra='<h3>Связанные дефекты</h3>'+(ds.length?ds.map(d=>'<div class="finding '+d.sev+'"><b>'+esc(d.type)+'</b> · '+SEV[d.sev]+' · '+DSTATUS[d.status]+'<br><small>'+esc(d.cause)+'</small></div>').join(''):'<p class="muted">Дефектов нет</p>')
  +'<button class="btn sm" data-act="newdef:'+esc(r.id)+'">+ Дефект по партии</button>'
  +'<div class="calcbox"><b>Ресурсы партии</b><p>Вода '+r.water+' м³ · пар '+r.steam+' кг · себестоимость '+money(r.cost)+' · модуль ванны 1:'+(r.volume/r.load).toFixed(1)+'</p></div>';}
 if(col==='stock'&&r){const mv=DB.moves.filter(m=>m.item===r.id).slice(-8).reverse();
  extra='<h3>Движения</h3><div class="tablewrap"><table><tbody>'+(mv.map(m=>'<tr><td>'+esc(m.date)+'</td><td>'+esc(m.type)+'</td><td>'+m.qty+'</td><td>'+esc(m.doc)+'</td></tr>').join('')||'<tr><td>Нет движений</td></tr>')+'</tbody></table></div>'
  +'<div class="row"><button class="btn sm" data-act="move:'+esc(r.id)+':in">Приход</button><button class="btn sm ghost" data-act="move:'+esc(r.id)+':out">Расход</button><button class="btn sm ghost" data-act="move:'+esc(r.id)+':write">Списание</button></div>';}
 return '<div class="dhead"><h2>'+title+'</h2><button class="icon" data-act="drawer:close" aria-label="Закрыть">✕</button></div>'
 +'<form id="dform" data-col="'+col+'" data-id="'+esc(id||'')+'"><div class="grid2">'+SCHEMA[col].map(f=>field(f,r)).join('')+'</div>'
 +'<p class="cta"><button class="btn" type="submit">Сохранить</button>'+(r?'<button class="btn danger" type="button" data-act="del:'+col+':'+esc(r.id)+'">Удалить</button>':'')+'<button class="btn ghost" type="button" data-act="drawer:close">Отмена</button></p></form>'+extra;}
export function moveHTML(id,type){const it=DB.stock.find(x=>x.id===id);
 const t={in:'Приход',out:'Расход',write:'Списание'}[type];
 return '<div class="dhead"><h2>'+t+' · '+esc(it.name)+'</h2><button class="icon" data-act="drawer:close" aria-label="Закрыть">✕</button></div>'
 +'<p class="muted">Остаток: <b>'+it.qty+' '+it.unit+'</b> · минимум '+it.min+'</p>'
 +'<form id="mform" data-id="'+esc(id)+'" data-type="'+type+'"><div class="grid2">'
 +'<label>Количество, '+it.unit+'<input data-f="qty" type="number" step="0.1" value="'+(type==='in'?100:10)+'" min="0.1"></label>'
 +'<label>Документ / партия<input data-f="doc" value="'+(type==='in'?'Накладная ':'Партия П-')+'"></label>'
 +'<label>Оператор<select data-f="user">'+list(OPERATORS,OPERATORS[0])+'</select></label>'
 +'<label>Комментарий<input data-f="note" value=""></label></div>'
 +'<p class="cta"><button class="btn" type="submit">Провести</button><button class="btn ghost" type="button" data-act="drawer:close">Отмена</button></p></form>';}
export function consumeHTML(){
 return '<div class="dhead"><h2>Расход по программе</h2><button class="icon" data-act="drawer:close" aria-label="Закрыть">✕</button></div>'
 +'<form id="cform"><div class="grid2"><label>Программа<select data-f="prog">'+Object.keys(DOSES).map(p=>'<option value="'+p+'"'+(p==='10'?' selected':'')+'>'+p+'</option>').join('')+'</select></label>'
 +'<label>Объём ванны, л<input data-f="vol" type="number" value="1600"></label><label>Загрузка, кг<input data-f="load" type="number" value="200"></label>'
 +'<label>Краситель<select data-f="dye">'+DB.stock.filter(x=>x.cat==='Красители').map(x=>'<option value="'+esc(x.id)+'">'+esc(x.name)+'</option>').join('')+'</select></label></div>'
 +'<p class="cta"><button class="btn" type="submit">Рассчитать и списать</button><button class="btn ghost" type="button" data-act="drawer:close">Отмена</button></p></form><div id="cout"></div>';}
export function consumeCalc(prog,vol,load,dyeId){const d=DOSES[prog],rows=[];
 NEEDMAP.forEach(([k,name,mult])=>{const kg=d[k]*vol/1000*mult;const it=DB.stock.find(x=>x.name===name);rows.push({name,kg: +kg.toFixed(2),it,ok:it&&it.qty>=kg});});
 const dyeKg=d.dye/100*load;const di=DB.stock.find(x=>x.id===dyeId);rows.push({name:di?di.name:'Краситель',kg:+dyeKg.toFixed(3),it:di,ok:di&&di.qty>=dyeKg});
 return rows;}
export function applyConsume(rows,doc,user){snap('списание по программе');
 rows.forEach(r=>{if(!r.it)return;r.it.qty=+(r.it.qty-r.kg).toFixed(2);DB.moves.push({id:uid('M'),date:'2026-12-05',item:r.it.id,type:'Расход',qty:r.kg,doc,note:'Программа',user});});
 save();}
export function saveForm(col,id,data){
 const num=['load','dE','pH','wash','rub','reworks','qty','min','max','price','lossKg','lossCost','program'];
 num.forEach(k=>{if(k in data)data[k]=parseFloat(data[k])||0;});
 if(id){const r=DB[col].find(x=>x.id===id);snap('изменение '+(r.id||r.name));Object.assign(r,data);}
 else{snap('создание записи');const rec=Object.assign({},data);rec.id=col==='batches'?(data.id||uid('П-')):col==='defects'?uid('Б-'):uid('X');
  if(col==='batches'){const m=MACHINES.find(x=>x.id===rec.machine)||MACHINES[0];rec.volume=m.vol;rec.water=+(rec.load*8/1000*6).toFixed(2);rec.steam=Math.round(rec.load*1.35);rec.cost=Math.round(rec.load*6.2+rec.reworks*rec.load*1.8);}
  DB[col].unshift(rec);}
 save();}
export function applyMove(id,type,data){const it=DB.stock.find(x=>x.id===id);snap(type+' '+it.name);
 const q=Math.abs(parseFloat(data.qty)||0);
 it.qty=+(type==='in'?it.qty+q:Math.max(0,it.qty-q)).toFixed(2);
 DB.moves.push({id:uid('M'),date:'2026-12-05',item:id,type:{in:'Приход',out:'Расход',write:'Списание'}[type],qty:q,doc:data.doc||'',note:data.note||'',user:data.user||OPERATORS[0]});
 save();}
export function csv(tab,rows){
 const cols=tab==='batches'?['id','date','machine','program','tone','shade','load','dE','pH','wash','rub','status','operator','reworks','water','steam','cost']:tab==='defects'?['id','batch','type','sev','cause','action','owner','status','lossKg','lossCost','date']:['id','name','cat','unit','qty','min','max','lot','expiry','supplier','price','loc','hazard'];
 return '\ufeff'+cols.join(';')+'\n'+rows.map(r=>cols.map(c=>String(r[c]??'').replace(/;/g,',')).join(';')).join('\n');}
EOF

cat > public/assets/studio.css <<'EOF'
:root{--rowpad:8px;--ui-scale:100%;--ok:#2e9e5b;--warn:#e8a020;--danger:#d33a52;--info:#1f6fb2;--scrim:rgba(6,9,26,.72);--overlay:#232b6b}
body.studio{background:var(--bg)}
.studio-bg{position:fixed;inset:0;z-index:-2;background:radial-gradient(900px 620px at 8% -8%,#2a3590 0%,transparent 62%),radial-gradient(760px 520px at 96% 4%,#0e9aa733 0%,transparent 60%),radial-gradient(820px 640px at 62% 108%,#c22f4c26 0%,transparent 62%),linear-gradient(165deg,#0b0f2b,#131a45 58%,#080b20)}
.studio-bg i{position:absolute;border-radius:50%;filter:blur(72px);opacity:.34;mix-blend-mode:screen}
.studio-bg i:nth-child(1){width:460px;height:460px;left:-120px;top:-90px;background:radial-gradient(circle,#3a49c9,transparent 70%);animation:dr1 28s ease-in-out infinite alternate}
.studio-bg i:nth-child(2){width:400px;height:400px;right:-110px;top:26%;background:radial-gradient(circle,#0e9aa7,transparent 70%);animation:dr2 34s ease-in-out infinite alternate}
.studio-bg i:nth-child(3){width:380px;height:380px;left:38%;bottom:-160px;background:radial-gradient(circle,#b0348c,transparent 70%);animation:dr3 40s ease-in-out infinite alternate}
@keyframes dr1{to{transform:translate(80px,60px) scale(1.12)}}
@keyframes dr2{to{transform:translate(-70px,-46px) scale(1.08)}}
@keyframes dr3{to{transform:translate(56px,-64px) scale(1.14)}}
.grain{position:fixed;inset:0;z-index:-1;pointer-events:none;opacity:.055;background-image:url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='150' height='150'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='2'/></filter><rect width='150' height='150' filter='url(%23n)'/></svg>")}
#app{font-size:var(--ui-scale)}
*{scrollbar-width:thin;scrollbar-color:var(--turq) #0d1233}
::-webkit-scrollbar{width:11px;height:11px}
::-webkit-scrollbar-track{background:#0d1233;border-radius:8px}
::-webkit-scrollbar-thumb{background:linear-gradient(180deg,var(--turq),var(--indigo));border-radius:8px;border:2px solid #0d1233}
::-webkit-scrollbar-thumb:hover{background:linear-gradient(180deg,var(--amber),var(--madder))}
::-webkit-scrollbar-corner{background:#0d1233}
.stabs{display:flex;gap:6px;overflow-x:auto;padding:9px 2px;position:sticky;top:58px;background:linear-gradient(180deg,#0b0f2bf2,#0b0f2bcc);backdrop-filter:blur(8px);z-index:30;border-bottom:1px solid var(--line)}
.stabs button{flex:0 0 auto;white-space:nowrap;background:var(--surface);color:var(--dim);border:1px solid var(--line);border-radius:20px;padding:8px 14px;font:inherit;font-size:13px;cursor:pointer;transition:.18s}
.stabs button:hover{color:#fff;border-color:var(--turq);transform:translateY(-1px)}
.stabs button.on{background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff;border-color:transparent;box-shadow:0 6px 18px #0e9aa740}
.ctl{position:sticky;top:105px;z-index:29;display:flex;gap:10px;align-items:flex-end;overflow-x:auto;padding:10px;margin:0 0 12px;background:rgba(19,26,69,.94);border:1px solid var(--line);border-radius:14px;backdrop-filter:blur(10px)}
.ctl .c{flex:0 0 auto;display:flex;flex-direction:column;gap:4px}
.ctl .c>span{font-size:9.5px;letter-spacing:.13em;text-transform:uppercase;color:var(--dim);font-weight:700}
.ctl input[type=search]{width:170px}
.ctl select{width:auto;min-width:120px;padding:7px 9px;font-size:13px}
.ctl input[type=range]{width:104px;accent-color:var(--turq)}
.ctl input[type=color]{width:40px;height:32px;padding:2px;border-radius:8px;background:#0d1233;border:1px solid var(--line);cursor:pointer}
.ctl .val{font-size:11px;color:var(--amber);font-weight:700;min-width:38px}
.ctl .sw{display:flex;align-items:center;gap:6px;font-size:12px;color:var(--dim);cursor:pointer;white-space:nowrap}
.ctl .sw input{width:16px;height:16px;accent-color:var(--turq)}
.ctl .btn.sm{padding:7px 11px;font-size:12px}
.spanel{display:none;animation:pop .34s cubic-bezier(.2,.7,.2,1)}
.spanel.on{display:block}
@keyframes pop{from{opacity:0;transform:translateY(12px)}to{opacity:1;transform:none}}
body.no-motion *{animation:none!important;transition:none!important}
.kpis{display:grid;gap:10px;grid-template-columns:repeat(auto-fit,minmax(132px,1fr));margin:12px 0}
.kpis.col{grid-template-columns:repeat(auto-fit,minmax(120px,1fr))}
.kpi{background:linear-gradient(150deg,var(--surface),#161d4d);border:1px solid var(--line);border-radius:12px;padding:12px;animation:pop .4s backwards}
.kpi:nth-child(2){animation-delay:.05s}.kpi:nth-child(3){animation-delay:.1s}.kpi:nth-child(4){animation-delay:.15s}.kpi:nth-child(5){animation-delay:.2s}
.kpi b{display:block;font-size:21px;color:var(--amber);line-height:1.2}
.kpi span{font-size:11.5px;color:var(--dim)}
.kpi.err b{color:var(--danger)}.kpi.warn b{color:var(--warn)}.kpi.ok b{color:var(--ok)}
.chart{width:100%;height:auto;background:linear-gradient(160deg,#1a2158,#141a45);border:1px solid var(--line);border-radius:12px;padding:8px;margin:10px 0;display:block}
.chart.gauge,.chart.donut{max-width:300px;margin-inline:auto}
.spark{width:90px;height:24px}
.split{display:grid;gap:16px;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));align-items:start}
.kpi-top{grid-template-columns:minmax(240px,320px) 1fr}
.legend{display:flex;flex-wrap:wrap;gap:10px;font-size:11px;color:var(--dim);margin:4px 0 12px}
.legend i{display:inline-block;width:10px;height:10px;border-radius:2px;margin-right:5px;vertical-align:-1px}
.muted{color:var(--dim);font-size:12.5px}
.grid-t td,.grid-t th{padding:var(--rowpad) 9px}
.grid-t tbody tr{transition:background .14s,box-shadow .14s}
.grid-t tbody tr:hover{background:#0e9aa714}
.grid-t tbody tr.sel{background:#232d7a55;box-shadow:inset 3px 0 0 var(--turq)}
.grid-t tbody tr.low{box-shadow:inset 3px 0 0 var(--danger)}
.grid-t tbody tr.dragover{box-shadow:inset 0 3px 0 var(--amber)}
.grid-t tbody tr.dragging{opacity:.45}
.ck{width:34px}.dh{width:26px;cursor:grab;color:#8f97c9;user-select:none}
.link{background:none;border:0;color:var(--turq);font:inherit;font-weight:600;cursor:pointer;padding:0;text-decoration:none}
.link:hover{color:var(--amber);text-decoration:underline}
.st,.tone,.de,.sev{display:inline-block;border-radius:5px;padding:1px 7px;font-size:11.5px;font-weight:600;white-space:nowrap}
.s-ok{background:#2e9e5b26;color:#7fd6a0;border:1px solid #2e9e5b66}
.s-rework{background:#e8a02026;color:#f3c76b;border:1px solid #e8a02066}
.s-redye{background:#d33a5226;color:#ff9aa8;border:1px solid #d33a5266}
.s-run{background:#1f6fb226;color:#8fc4f0;border:1px solid #1f6fb266}
.t-light{background:#0e9aa722;color:#7fe3ec}.t-medium{background:#1f6fb222;color:#9fd0f5}.t-dark{background:#b0348c22;color:#f0a3dc}.t-black{background:#5a6b9e33;color:#c9d2f0}
.de.good{background:#2e9e5b26;color:#7fd6a0}.de.mid{background:#e8a02026;color:#f3c76b}.de.bad{background:#d33a5226;color:#ff9aa8}
.views{display:flex;flex-wrap:wrap;gap:6px;align-items:center;margin:10px 0}
.vlabel{font-size:11px;color:var(--dim);text-transform:uppercase;letter-spacing:.1em}
.chip{background:var(--surface);border:1px solid var(--line);color:var(--dim);border-radius:16px;padding:5px 11px;font:inherit;font-size:12px;cursor:pointer;transition:.16s}
.chip:hover{color:#fff;border-color:var(--turq)}
.chip.x{padding:5px 8px;color:#ff9aa8}
.chip.add{border-style:dashed;color:var(--turq)}
.vname{width:120px;padding:5px 9px;font-size:12px}
.bulkbar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;background:linear-gradient(120deg,#232d7a,#0e9aa733);border:1px solid var(--turq);border-radius:12px;padding:9px 12px;margin:10px 0;animation:pop .25s}
.btn.sm{padding:6px 11px;font-size:12px;border-radius:8px}
.btn.danger{background:linear-gradient(120deg,#8e1f30,var(--danger))}
.kanban{display:grid;gap:12px;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));margin:12px 0}
.kcol{background:#141a45cc;border:1px solid var(--line);border-radius:14px;padding:10px;min-height:160px;transition:.18s}
.kcol.over{border-color:var(--amber);background:#e8a0201a}
.kcol h3{display:flex;justify-content:space-between;align-items:center;font-size:14px;margin:2px 4px 10px;color:#fff}
.cnt{background:var(--surface);border:1px solid var(--line);border-radius:12px;padding:1px 9px;font-size:12px;color:var(--amber)}
.kcard{background:linear-gradient(150deg,var(--surface),#171f52);border:1px solid var(--line);border-left:4px solid var(--line);border-radius:11px;padding:10px;margin-bottom:9px;cursor:grab;transition:.16s}
.kcard:hover{transform:translateY(-2px);box-shadow:0 8px 22px #0006}
.kcard.dragging{opacity:.4}
.kcard.sev-crit{border-left-color:var(--danger)}.kcard.sev-major{border-left-color:var(--warn)}.kcard.sev-minor{border-left-color:var(--info)}
.khead{display:flex;align-items:center;gap:7px;margin-bottom:5px}
.khead .sev{margin-left:auto;background:#ffffff12;color:var(--dim)}
.kcard b{color:#fff;font-size:13.5px}
.kcard p{margin:4px 0}
.kloss{font-size:12px;color:var(--amber)}
.mini{width:100%;padding:5px 7px;font-size:12px;margin-top:5px}
.qtycell{min-width:170px}
.bar{position:relative;height:7px;background:#0d1233;border-radius:5px;margin:5px 0 3px;overflow:hidden}
.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--turq),var(--indigo));border-radius:5px;transition:width .4s}
.bar u{position:absolute;top:-2px;width:2px;height:11px;background:var(--amber)}
.calcbox{background:#0e9aa71a;border:1px solid #0e9aa755;border-radius:10px;padding:10px;margin:12px 0;font-size:13px}
.finding{border-left:4px solid var(--line);background:var(--surface);border-radius:8px;padding:9px 11px;margin:7px 0;font-size:13px}
.finding.crit{border-color:var(--danger)}.finding.major{border-color:var(--warn)}.finding.minor{border-color:var(--info)}
.finding.error{border-color:var(--danger)}.finding.warn{border-color:var(--warn)}
.finding .code{font-family:ui-monospace,monospace;color:var(--turq);font-size:12px}
.finding .step{float:right;color:var(--dim);font-size:12px}
tr.bad{background:#d33a5222!important}tr.warnc{background:#e8a02022!important}
.row{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:10px 0}
.hintbox{background:#0e9aa71a;border:1px solid #0e9aa755;border-radius:10px;padding:10px 12px;font-size:13px;margin:10px 0}
#scrim{position:fixed;inset:0;background:var(--scrim);backdrop-filter:blur(3px);z-index:70;opacity:0;pointer-events:none;transition:opacity .25s}
#scrim.on{opacity:1;pointer-events:auto}
#drawer{position:fixed;top:0;right:0;height:100%;width:min(520px,100%);background:linear-gradient(170deg,#151c4b,#0e1334);border-left:1px solid var(--turq);box-shadow:-20px 0 60px #000a;z-index:80;transform:translateX(102%);transition:transform .3s cubic-bezier(.2,.7,.2,1);overflow-y:auto;padding:16px}
#drawer.on{transform:none}
.dhead{display:flex;align-items:flex-start;gap:10px;justify-content:space-between;border-bottom:1px solid var(--line);padding-bottom:10px;margin-bottom:12px}
.dhead h2{margin:0;font-size:18px;color:#fff}
.icon{background:var(--surface);border:1px solid var(--line);color:var(--txt);border-radius:9px;width:34px;height:34px;cursor:pointer;font-size:15px;flex:0 0 auto}
.icon:hover{border-color:var(--danger);color:#ff9aa8}
#toast{position:fixed;left:50%;bottom:22px;transform:translate(-50%,26px);z-index:90;display:flex;gap:12px;align-items:center;background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff;padding:11px 16px;border-radius:12px;box-shadow:0 14px 36px #000a;font-size:13.5px;font-weight:600;opacity:0;pointer-events:none;transition:.26s;max-width:92vw}
#toast.on{opacity:1;transform:translate(-50%,0);pointer-events:auto}
#toast button{background:#ffffff26;border:1px solid #ffffff55;color:#fff;border-radius:8px;padding:5px 11px;font:inherit;font-size:12px;cursor:pointer}
#toast button:hover{background:#ffffff3d}
@media(max-width:860px){.stabs{top:56px}.ctl{top:102px}.kpi-top{grid-template-columns:1fr}#drawer{width:100%}}
@media print{.stabs,.ctl,#drawer,#scrim,#toast,header,footer,.studio-bg,.grain,.row,.views,.bulkbar{display:none!important}body{background:#fff;color:#000}.chart{background:#fff;border:1px solid #000}.kpi{background:#fff;border:1px solid #000}.kpi b,.kpi span{color:#000}}
EOF

cat > public/studio.html <<'EOF'
<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#141a4d"><meta name="robots" content="noindex,nofollow">
<title>Студия технолога — Хроматека Полесья</title><link rel="icon" href="/assets/icon.svg"><link rel="manifest" href="/manifest.webmanifest">
<link rel="stylesheet" href="/assets/app.css"><link rel="stylesheet" href="/assets/studio.css"></head><body class="studio">
<div class="studio-bg"><i></i><i></i><i></i></div><div class="grain"></div>
<header><span class="brand"><b>ХРОМАТЕКА · СТУДИЯ</b></span><nav><a href="/">На сайт</a><a href="/programs">Программы</a><a href="/calc">Калькулятор</a><a href="/admin">Рецептуры</a></nav></header>
<main id="main">
<section id="gate" class="panelbox"><h1>Вход в студию</h1><p class="muted">Доступ для сотрудников химической лаборатории</p><form id="lf"><label>Логин<input id="u" autocomplete="username"></label><label>Пароль<input id="p" type="password" autocomplete="current-password"></label><p class="cta"><button class="btn">Войти</button></p><p id="err" class="err"></p></form></section>
<div id="app" hidden>
<div class="stabs" id="tabs" role="tablist" aria-label="Разделы студии"></div>
<div class="ctl" id="ctl" role="region" aria-label="Панель управления">
 <div class="c"><span>Поиск</span><input type="search" data-ctl="q" placeholder="партия, тон, химикат…" aria-label="Поиск"></div>
 <div class="c"><span>Аппарат</span><select data-ctl="machine" aria-label="Аппарат"></select></div>
 <div class="c"><span>Статус / категория</span><select data-ctl="status" aria-label="Статус"></select></div>
 <div class="c"><span>Период</span><select data-ctl="period" aria-label="Период"><option value="7">7 дней</option><option value="30">30 дней</option><option value="90">90 дней</option><option value="all">Всё время</option></select></div>
 <div class="c"><span>Сортировка</span><select data-ctl="sort" aria-label="Сортировка"></select></div>
 <div class="c"><span>Плотность</span><div class="row" style="margin:0;gap:6px"><input type="range" data-ctl="density" min="0" max="2" step="1" aria-label="Плотность строк"><b class="val" data-v="density"></b></div></div>
 <div class="c"><span>Масштаб</span><div class="row" style="margin:0;gap:6px"><input type="range" data-ctl="scale" min="90" max="125" step="5" aria-label="Масштаб интерфейса"><b class="val" data-v="scale"></b></div></div>
 <div class="c"><span>Цель RFT</span><div class="row" style="margin:0;gap:6px"><input type="range" data-ctl="target" min="70" max="100" step="1" aria-label="Цель RFT"><b class="val" data-v="target"></b></div></div>
 <div class="c"><span>Акцент</span><input type="color" data-ctl="accent" aria-label="Цвет акцента"></div>
 <div class="c"><span>Фильтры</span><label class="sw"><input type="checkbox" data-ctl="problem">только проблемные</label></div>
 <div class="c"><span>Отклик</span><label class="sw"><input type="checkbox" data-ctl="motion" checked>анимации</label></div>
 <div class="c"><span>Действия</span><div class="row" style="margin:0;gap:6px"><button class="btn sm ghost" data-act="reset">Сброс</button><button class="btn sm ghost" data-act="randomize">Демо</button><button class="btn sm ghost" data-act="undo">Отменить</button></div></div>
</div>
<section class="spanel" data-p="dash" role="tabpanel"></section>
<section class="spanel" data-p="batches" role="tabpanel"></section>
<section class="spanel" data-p="defects" role="tabpanel"></section>
<section class="spanel" data-p="stock" role="tabpanel"></section>
<section class="spanel" data-p="kpi" role="tabpanel"></section>
<section class="spanel" data-p="prog" role="tabpanel"></section>
<section class="spanel" data-p="valid" role="tabpanel"></section>
<section class="spanel" data-p="grad" role="tabpanel"></section>
<section class="spanel" data-p="charts" role="tabpanel"></section>
<section class="spanel" data-p="rec" role="tabpanel"></section>
<section class="spanel" data-p="log" role="tabpanel"></section>
<section class="spanel" data-p="set" role="tabpanel"></section>
</div></main>
<footer><p>ОАО «Полесье» · Пинск · Студия технолога · данные хранятся локально в браузере</p></footer>
<div id="scrim"></div><aside id="drawer" role="dialog" aria-modal="true" aria-label="Карточка записи"></aside>
<div id="toast" role="status"></div>
<script type="module" src="/assets/studio.js"></script></body></html>
EOF

cat > public/assets/studio.js <<'EOF'
import {PROGRAMS,norm,CHEM} from './pdata.js';
import {validate,autofix,DEFAULTS,RULES} from './validate.js';
import {profileSVG,barsSVG,phases,resources} from './charts.js';
import {DB,save,snap,undo,canUndo,reseed,randomize,MACHINES,TONES,STATUS,DSTATUS,CATS,metrics} from './opsdata.js';
import {gauge,HUES} from './opscharts.js';
import * as OPS from './ops.js';
const $=s=>document.querySelector(s),$$=s=>[...document.querySelectorAll(s)];
const esc=s=>String(s??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const LS={get:(k,d)=>{try{const v=JSON.parse(localStorage.getItem(k));return v??d}catch{return d}},set:(k,v)=>localStorage.setItem(k,JSON.stringify(v))};
let cfg=Object.assign({},DEFAULTS,LS.get('cfg',{}));
let store=LS.get('progs',null)||JSON.parse(JSON.stringify(PROGRAMS));
let cur=0,csrf='',dragId=null;
const ui=Object.assign({q:'',machine:'',status:'',period:'90',sort:'date-desc',density:1,scale:100,target:85,problem:false,motion:true,accent:'#0e9aa7',tab:'dash'},LS.get('ui',{}));
const sel=new Set();
const P=()=>store[cur],F=()=>validate(P(),cfg);
const TABS=[['dash','Обзор'],['batches','Журнал партий'],['defects','Брак / перекрасы'],['stock','Склад'],['kpi','KPI RFT'],['prog','Программы'],['valid','Валидатор'],['grad','Градиенты'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал проверок'],['set','Настройки']];
const SORTS={batches:[['date-desc','Дата ↓'],['date-asc','Дата ↑'],['load-desc','Загрузка ↓'],['dE-desc','ΔE ↓'],['id-asc','№ ↑'],['manual','Ручной порядок']],defects:[['date-desc','Дата ↓'],['loss-desc','Потери ↓'],['id-asc','№ ↑']],stock:[['value-desc','Сумма ↓'],['qty-asc','Остаток ↑'],['exp-asc','Срок ↑'],['id-asc','Код ↑']]};
function toast(msg,undoable){const t=$('#toast');t.innerHTML='<span>'+esc(msg)+'</span>'+(undoable?'<button data-act="undo">Отменить</button>':'');t.classList.add('on');clearTimeout(t._h);t._h=setTimeout(()=>t.classList.remove('on'),undoable?8000:2600);}
function openDrawer(html){$('#drawer').innerHTML=html;$('#drawer').classList.add('on');$('#scrim').classList.add('on');const f=$('#drawer').querySelector('input,select,textarea,button');if(f)f.focus();}
function closeDrawer(){$('#drawer').classList.remove('on');$('#scrim').classList.remove('on');}
function ctlFill(){
 const m=$('#ctl [data-ctl=machine]');m.innerHTML='<option value="">Все аппараты</option>'+MACHINES.map(x=>'<option value="'+x.id+'">'+esc(x.name)+'</option>').join('');m.value=ui.machine;
 const s=$('#ctl [data-ctl=status]');
 const opts=ui.tab==='batches'?Object.entries(STATUS):ui.tab==='defects'?Object.entries(DSTATUS):ui.tab==='stock'?CATS.map(c=>[c,c]):[];
 s.innerHTML='<option value="">Все</option>'+opts.map(([k,v])=>'<option value="'+esc(k)+'">'+esc(v)+'</option>').join('');s.value=ui.status;s.disabled=!opts.length;
 const so=$('#ctl [data-ctl=sort]');const list=SORTS[ui.tab]||SORTS.batches;
 so.innerHTML=list.map(([k,v])=>'<option value="'+k+'">'+v+'</option>').join('');so.value=list.some(x=>x[0]===ui.sort)?ui.sort:list[0][0];ui.sort=so.value;so.disabled=!SORTS[ui.tab];
 $('#ctl [data-ctl=period]').value=ui.period;
 $('#ctl [data-ctl=density]').value=ui.density;$('#ctl [data-v=density]').textContent=['плотно','средне','свободно'][ui.density];
 $('#ctl [data-ctl=scale]').value=ui.scale;$('#ctl [data-v=scale]').textContent=ui.scale+'%';
 $('#ctl [data-ctl=target]').value=ui.target;$('#ctl [data-v=target]').textContent=ui.target+'%';
 $('#ctl [data-ctl=accent]').value=ui.accent;
 $('#ctl [data-ctl=problem]').checked=ui.problem;$('#ctl [data-ctl=motion]').checked=ui.motion;
 if(document.activeElement!==$('#ctl [data-ctl=q]'))$('#ctl [data-ctl=q]').value=ui.q;
 document.documentElement.style.setProperty('--rowpad',[4,8,13][ui.density]+'px');
 document.documentElement.style.setProperty('--ui-scale',ui.scale+'%');
 document.documentElement.style.setProperty('--turq',ui.accent);
 document.body.classList.toggle('no-motion',!ui.motion);
}
function tabs(){$('#tabs').innerHTML=TABS.map(([k,t])=>'<button role="tab" data-t="'+k+'" aria-selected="'+(k===ui.tab)+'"'+(k===ui.tab?' class="on"':'')+'>'+t+'</button>').join('');
 $$('.spanel').forEach(s=>s.classList.toggle('on',s.dataset.p===ui.tab));}
function keepScroll(fn){const w=$('.spanel.on .tablewrap');const y=w?w.scrollTop:0,x=w?w.scrollLeft:0;fn();const w2=$('.spanel.on .tablewrap');if(w2){w2.scrollTop=y;w2.scrollLeft=x;}}
function render(){
 ctlFill();tabs();
 const ctx={ui,sel,cfg};const el=$('.spanel.on');if(!el)return;
 keepScroll(()=>{
  if(ui.tab==='batches')el.innerHTML=OPS.renderBatches(ctx);
  else if(ui.tab==='defects')el.innerHTML=OPS.renderDefects(ctx);
  else if(ui.tab==='stock')el.innerHTML=OPS.renderStock(ctx);
  else if(ui.tab==='kpi')el.innerHTML=OPS.renderKPI(ctx);
  else legacy(el);
 });
}
function selProg(){return '<div class="row"><label>Программа</label><select data-act="progsel">'+store.map((p,i)=>'<option value="'+i+'"'+(i===cur?' selected':'')+'>'+esc(p.name)+'</option>').join('')+'</select><button class="btn ghost" data-act="reval">Проверить</button></div>';}
function logRun(){const f=F(),j=LS.get('journal',[]);j.unshift({t:new Date().toLocaleString('ru-RU'),p:P().name,e:f.filter(x=>x.sev==='error').length,w:f.filter(x=>x.sev==='warn').length});LS.set('journal',j.slice(0,60));}
function findings(){const f=F();return f.length?f.map(x=>'<div class="finding '+x.sev+'"><span class="step">шаг '+x.n+'</span><span class="code">'+x.code+'</span> <b>'+(x.sev==='error'?'Ошибка':'Предупреждение')+'</b><br>'+esc(x.msg)+(x.fix?' <em>· автоисправимо</em>':'')+'</div>').join(''):'<div class="hintbox">✓ Замечаний нет — программа соответствует правилам.</div>';}
function stepTable(){const f=F(),bad=new Set(f.filter(x=>x.sev==='error').map(x=>x.n)),wr=new Set(f.filter(x=>x.sev==='warn').map(x=>x.n));
 return '<div class="tablewrap"><table class="wide grid-t"><thead><tr><th>№</th><th>Тип</th><th>Параметры</th></tr></thead><tbody>'+norm(P()).map(s=>{let d='';
  if(s.fn==='start'||s.fn==='end')d='системная';
  else if(s.fn==='call')d='вызов: '+(CHEM[s.chem]||s.chem)+' → '+s.target;
  else if(s.fn==='transfer')d=s.temp+' °C, '+s.level+' см, '+s.min+' мин';
  else if(s.fn==='temp')d=s.temp+' °C, градиент '+s.grad+', выдержка '+(s.hold===null?'—':s.hold)+' мин · '+s.label;
  else if(s.fn==='dose')d=s.tank+', '+(s.grad>0?'градиент '+s.grad:'ЛИНЕЙНО '+s.min+' мин')+', '+s.temp+' °C, '+(s.medium==='fresh'?'свежая вода':'КРАСИЛЬНАЯ ВАННА');
  else d=(s.mode==='full'?'ПОЛНЫЙ':'частичный')+', '+s.min+' мин, насос '+s.pump;
  const pb=P().pb&&P().pb[s.n]?'<br><small class="muted">ПБ: '+P().pb[s.n][0]+' °C / '+P().pb[s.n][1]+' см</small>':'';
  return '<tr class="'+(bad.has(s.n)?'bad':wr.has(s.n)?'warnc':'')+'"><td>'+String(s.n).padStart(3,'0')+'</td><td>'+s.fn+'</td><td>'+esc(d)+pb+'</td></tr>';}).join('')+'</tbody></table></div>';}
function legacy(el){
 if(ui.tab==='dash'){const bs=OPS.filterRows('batches',ui),m=metrics(bs,ui.target),f=F(),low=DB.stock.filter(x=>x.qty<x.min).length,open=DB.defects.filter(d=>d.status!=='closed').length;
  el.innerHTML='<h1>Обзор лаборатории</h1><div class="kpis"><div class="kpi ok"><b>'+m.rftPct+'%</b><span>right-first-time</span></div><div class="kpi"><b>'+m.total+'</b><span>партий за период</span></div><div class="kpi warn"><b>'+open+'</b><span>открытых дефектов</span></div><div class="kpi err"><b>'+low+'</b><span>позиций ниже мин.</span></div><div class="kpi"><b>'+m.dE+'</b><span>средний ΔE</span></div><div class="kpi '+(f.filter(x=>x.sev==='error').length?'err':'ok')+'"><b>'+f.filter(x=>x.sev==='error').length+'</b><span>ошибок в программе</span></div></div>'
  +'<div class="split kpi-top"><div>'+gauge(m.rftPct,m.target,ui.accent)+'</div><div><h2>Текущая программа</h2>'+selProg()+'<p class="muted">'+esc(P().name)+' · '+norm(P()).length+' шагов</p>'+profileSVG(P())+'</div></div>'
  +'<div class="hintbox">Панель управления сверху действует на все вкладки: поиск, фильтры, период, сортировка, плотность, масштаб, цель RFT и акцент применяются мгновенно.</div>';}
 if(ui.tab==='prog'){el.innerHTML='<h1>Программы T858</h1>'+selProg()+'<div class="row"><button class="btn" data-act="fix">Автоисправление</button><button class="btn ghost" data-act="exp">Экспорт JSON</button><button class="btn ghost" data-act="saveprog">Сохранить</button></div>'+findings()+'<h2>Шаги</h2>'+stepTable()+'<h2>Импорт JSON</h2><textarea id="imp" placeholder="Вставьте JSON программы"></textarea><p class="cta"><button class="btn ghost" data-act="doimp">Импортировать</button></p>';}
 if(ui.tab==='valid'){el.innerHTML='<h1>Валидатор</h1>'+selProg()+findings()+'<h2>Свод правил</h2><div class="tablewrap"><table class="grid-t"><thead><tr><th>Код</th><th>Правило</th></tr></thead><tbody>'+RULES.map(r=>'<tr><td>'+r[0]+'</td><td>'+r[1]+'</td></tr>').join('')+'</tbody></table></div>';}
 if(ui.tab==='grad'){el.innerHTML='<h1>Калькулятор градиентов</h1><div class="grid2"><label>От, °C<input id="t1" type="number" value="20"></label><label>До, °C<input id="t2" type="number" value="60"></label><label>Градиент, °C/мин<input id="g1" type="number" value="2" step="0.5"></label><label>Тон<select id="tone"><option value="light">светлый</option><option value="medium" selected>средний</option><option value="dark">тёмный</option><option value="black">чёрный</option></select></label></div><p class="cta"><button class="btn" data-act="gc">Рассчитать</button></p><div id="gout"></div>';gcalc();}
 if(ui.tab==='charts'){el.innerHTML='<h1>Графики программы</h1>'+selProg()+'<h2>Температурный профиль</h2>'+profileSVG(P())+'<h2>Время по фазам</h2>'+barsSVG(phases(P()))+'<h2>Ресурсы</h2><div class="kpis">'+Object.entries(resources(P())).map(([k,v])=>'<div class="kpi"><b>'+v+'</b><span>'+k+'</span></div>').join('')+'</div>';}
 if(ui.tab==='rec')recPanel();
 if(ui.tab==='log'){const j=LS.get('journal',[]);el.innerHTML='<h1>Журнал проверок</h1><div class="tablewrap"><table class="grid-t"><thead><tr><th>Время</th><th>Программа</th><th>Ошибки</th><th>Предупр.</th></tr></thead><tbody>'+(j.map(x=>'<tr><td>'+esc(x.t)+'</td><td>'+esc(x.p)+'</td><td>'+x.e+'</td><td>'+x.w+'</td></tr>').join('')||'<tr><td colspan="4">Пусто</td></tr>')+'</tbody></table></div><p class="cta"><button class="btn ghost" data-act="clrlog">Очистить</button></p>';}
 if(ui.tab==='set'){el.innerHTML='<h1>Настройки валидатора</h1><div class="grid2"><label>Макс. температура, °C<input id="s1" type="number" value="'+cfg.maxTemp+'"></label><label>Макс. градиент<input id="s2" type="number" step="0.5" value="'+cfg.maxGrad+'"></label><label>Мин. миграция, мин<input id="s3" type="number" value="'+cfg.minMigration+'"></label><label>Мыловка от, °C<input id="s4" type="number" value="'+cfg.soapMin+'"></label></div><p class="cta"><button class="btn" data-act="ssave">Сохранить</button> <button class="btn ghost" data-act="sreset">Сбросить программы</button> <button class="btn danger" data-act="reseed">Пересоздать демо-данные</button></p>';}
}
function gcalc(){const t1=+$('#t1').value,t2=+$('#t2').value,g=+$('#g1').value||1,tone=$('#tone').value,dT=Math.abs(t2-t1);
 $('#gout').innerHTML='<div class="kpis"><div class="kpi"><b>'+dT+' °C</b><span>перепад</span></div><div class="kpi"><b>'+(dT/g).toFixed(1)+' мин</b><span>время выхода</span></div></div>'
 +'<div class="tablewrap"><table class="grid-t"><thead><tr><th>Градиент</th><th>Время</th><th>Оценка</th></tr></thead><tbody>'+[1,1.5,2,2.5,3,4].map(x=>'<tr><td>'+x+' °C/мин</td><td>'+(dT/x).toFixed(1)+' мин</td><td>'+(x>cfg.maxGrad?'выше нормы':'в норме')+'</td></tr>').join('')+'</tbody></table></div>'
 +'<div class="tablewrap"><table class="grid-t"><tbody><tr><th>Дозирование</th><td>'+cfg.minDose[tone]+' мин</td></tr><tr><th>Фиксация</th><td>'+cfg.minFix[tone]+' мин</td></tr><tr><th>Миграция</th><td>'+cfg.minMigration+' мин</td></tr><tr><th>Мыловка</th><td>'+cfg.soapMin+'–'+cfg.soapMax+' °C</td></tr></tbody></table></div>'
 +'<div class="hintbox">При изотерме дозирование ведётся по времени, градиент 0. Охлаждение ограничено расходом охлаждающей воды.</div>';}
async function recPanel(){const el=$('[data-p=rec]');el.innerHTML='<h1>Рецептуры</h1><div id="rlist" class="muted">Загрузка…</div><form id="rf" class="panelbox"><label>Название<input id="rn"></label><label>Тон<input id="rt"></label><label>Фиксация<input id="rfx"></label><p class="cta"><button class="btn">Добавить</button></p></form>';
 try{const j=await(await fetch('/api/recipes')).json();
  $('#rlist').innerHTML='<div class="tablewrap"><table class="wide grid-t"><thead><tr><th>ID</th><th>Название</th><th>Тон</th><th>Фиксация</th><th></th></tr></thead><tbody>'+(j.items||[]).map(x=>'<tr><td>'+esc(x.id)+'</td><td>'+esc(x.name)+'</td><td>'+esc(x.tone)+'</td><td>'+esc(x.fix)+'</td><td><button class="btn sm danger" data-act="recdel:'+esc(x.id)+'">×</button></td></tr>').join('')+'</tbody></table></div>';
 }catch{$('#rlist').textContent='Недоступно';}
 $('#rf').onsubmit=async e=>{e.preventDefault();await fetch('/api/recipes',{method:'POST',headers:{'Content-Type':'application/json','X-CSRF':csrf},body:JSON.stringify({name:$('#rn').value,tone:$('#rt').value,fix:$('#rfx').value})});toast('Рецептура добавлена');recPanel();};}
function download(name,text,type){const b=new Blob([text],{type:type||'text/plain;charset=utf-8'});const a=document.createElement('a');a.href=URL.createObjectURL(b);a.download=name;document.body.appendChild(a);a.click();setTimeout(()=>{URL.revokeObjectURL(a.href);a.remove();},300);}
function bulk(act){const col=ui.tab,ids=[...sel];if(!ids.length)return;
 if(act==='clear'){sel.clear();render();return;}
 snap('массовое действие');
 if(act==='del'){DB[col]=DB[col].filter(r=>!ids.includes(r.id));}
 else if(col==='stock'&&act==='order'){const names=DB.stock.filter(r=>ids.includes(r.id)).map(r=>r.name+' — '+Math.max(0,r.max-r.qty)+' '+r.unit);download('zayavka.txt','Заявка на пополнение\n'+names.join('\n'));toast('Заявка сформирована');sel.clear();save();render();return;}
 else DB[col].forEach(r=>{if(ids.includes(r.id)){r.status=act;if(col==='batches'&&act==='ok'){r.reworks=0;}}});
 save();sel.clear();render();toast('Изменено записей: '+ids.length,true);}
document.addEventListener('click',async e=>{
 const t=e.target.closest('[data-act]');
 if(e.target.id==='scrim'){closeDrawer();return;}
 if(!t)return;
 const a=t.dataset.act,p=a.split(':');
 if(p[0]==='drawer'){closeDrawer();return;}
 if(p[0]==='undo'){const l=undo();toast(l?'Отменено: '+l:'Нечего отменять');render();return;}
 if(p[0]==='reset'){Object.assign(ui,{q:'',machine:'',status:'',period:'90',sort:'date-desc',problem:false});sel.clear();LS.set('ui',ui);render();toast('Фильтры сброшены');return;}
 if(p[0]==='randomize'){snap('демо-данные');randomize();render();toast('Сгенерирован новый демо-набор',true);return;}
 if(p[0]==='reseed'){snap('пересоздание');reseed();render();toast('Данные пересозданы',true);return;}
 if(p[0]==='print'){window.print();return;}
 if(p[0]==='sel'){const set=sel;set.has(p[2])?set.delete(p[2]):set.add(p[2]);render();return;}
 if(p[0]==='selall'){const rows=OPS.filterRows(ui.tab,ui);const all=rows.every(r=>sel.has(r.id));rows.forEach(r=>all?sel.delete(r.id):sel.add(r.id));render();return;}
 if(p[0]==='bulk'){bulk(p[2]);return;}
 if(p[0]==='new'){sel.clear();openDrawer(OPS.drawerHTML(p[1],null));return;}
 if(p[0]==='open'){openDrawer(OPS.drawerHTML(p[1],p[2]));return;}
 if(p[0]==='newdef'){closeDrawer();openDrawer(OPS.drawerHTML('defects',null));const s=$('#drawer [data-f=batch]');if(s)s.value=p[1];return;}
 if(p[0]==='del'){snap('удаление');DB[p[1]]=DB[p[1]].filter(r=>r.id!==p[2]);save();closeDrawer();render();toast('Запись удалена',true);return;}
 if(p[0]==='move'){openDrawer(OPS.moveHTML(p[1],p[2]));return;}
 if(p[0]==='consume'){openDrawer(OPS.consumeHTML());return;}
 if(p[0]==='export'){
  if(p[1]==='kpi'){const m=metrics(OPS.filterRows('batches',ui),ui.target);download('kpi-rft.json',JSON.stringify(m,null,2),'application/json');toast('Отчёт KPI выгружен');return;}
  download(p[1]+'.csv',OPS.csv(p[1],OPS.filterRows(p[1],ui)),'text/csv;charset=utf-8');toast('CSV выгружен');return;}
 if(p[0]==='view'){const tab=p[1],i=+p[2];
  if(a.startsWith('view:save')){const inp=$('.spanel.on .vname');const name=(inp&&inp.value.trim())||'Вид '+((DB.views[tab]||[]).length+1);
   DB.views[tab]=DB.views[tab]||[];DB.views[tab].push({name,q:ui.q,machine:ui.machine,status:ui.status,period:ui.period,sort:ui.sort,problem:ui.problem});save();render();toast('Вид «'+name+'» сохранён');return;}
  if(a.startsWith('view:apply')){Object.assign(ui,DB.views[tab][i]);delete ui.name;LS.set('ui',ui);render();toast('Вид применён');return;}
  if(a.startsWith('view:del')){snap('удаление вида');DB.views[tab].splice(i,1);save();render();toast('Вид удалён',true);return;}
  return;}
 if(p[0]==='recdel'){await fetch('/api/recipes?id='+encodeURIComponent(p[1]),{method:'DELETE',headers:{'X-CSRF':csrf}});toast('Рецептура удалена');recPanel();return;}
 if(a==='fix'){const n=autofix(P(),F(),cfg);LS.set('progs',store);logRun();render();toast('Применено исправлений: '+n);return;}
 if(a==='saveprog'){LS.set('progs',store);toast('Программы сохранены');return;}
 if(a==='exp'){download(P().id+'.json',JSON.stringify(P(),null,2),'application/json');return;}
 if(a==='doimp'){try{const o=JSON.parse($('#imp').value);if(!o.steps)throw 0;store[cur]=o;LS.set('progs',store);render();toast('Программа импортирована');}catch{toast('Некорректный JSON');}return;}
 if(a==='reval'){logRun();render();toast('Проверка выполнена');return;}
 if(a==='gc'){gcalc();return;}
 if(a==='clrlog'){LS.set('journal',[]);render();return;}
 if(a==='ssave'){cfg.maxTemp=+$('#s1').value;cfg.maxGrad=+$('#s2').value;cfg.minMigration=+$('#s3').value;cfg.soapMin=+$('#s4').value;LS.set('cfg',cfg);render();toast('Настройки сохранены');return;}
 if(a==='sreset'){store=JSON.parse(JSON.stringify(PROGRAMS));LS.set('progs',store);render();toast('Программы сброшены');return;}
});
document.addEventListener('change',e=>{
 const c=e.target.closest('[data-ctl]');
 if(c){const k=c.dataset.ctl;ui[k]=c.type==='checkbox'?c.checked:c.type==='range'||c.type==='number'?+c.value:c.value;
  if(k==='machine'||k==='status'||k==='period')sel.clear();LS.set('ui',ui);render();return;}
 const s=e.target.closest('[data-act]');
 if(s&&s.dataset.act.startsWith('status:')){const[,col,id]=s.dataset.act.split(':');snap('смена статуса');const r=DB[col].find(x=>x.id===id);r.status=s.value;save();render();toast('Статус обновлён',true);return;}
 if(s&&s.dataset.act==='progsel'){cur=+s.value;render();return;}
});
document.addEventListener('input',e=>{
 const c=e.target.closest('[data-ctl]');if(!c)return;const k=c.dataset.ctl;
 if(c.type==='range'||c.type==='color'||c.type==='search'){ui[k]=c.type==='range'?+c.value:c.value;LS.set('ui',ui);
  if(k==='density'||k==='scale'||k==='accent'||k==='motion'){ctlFill();if(k==='accent')render();}
  else render();}
});
document.addEventListener('submit',e=>{
 e.preventDefault();const f=e.target;
 if(f.id==='dform'){const data={};f.querySelectorAll('[data-f]').forEach(i=>data[i.dataset.f]=i.value);OPS.saveForm(f.dataset.col,f.dataset.id,data);closeDrawer();render();toast('Сохранено',true);return;}
 if(f.id==='mform'){const data={};f.querySelectorAll('[data-f]').forEach(i=>data[i.dataset.f]=i.value);OPS.applyMove(f.dataset.id,f.dataset.type,data);closeDrawer();render();toast('Движение проведено',true);return;}
 if(f.id==='cform'){const g=k=>f.querySelector('[data-f='+k+']');const rows=OPS.consumeCalc(g('prog').value,+g('vol').value,+g('load').value,g('dye').value);
  const miss=rows.filter(r=>!r.ok);
  $('#cout').innerHTML='<div class="tablewrap"><table class="grid-t"><thead><tr><th>Химикат</th><th>Требуется</th><th>Остаток</th><th>Статус</th></tr></thead><tbody>'+rows.map(r=>'<tr><td>'+esc(r.name)+'</td><td>'+r.kg+' кг</td><td>'+(r.it?r.it.qty:'—')+'</td><td>'+(r.ok?'<span class="st s-ok">достаточно</span>':'<span class="st s-redye">не хватает</span>')+'</td></tr>').join('')+'</tbody></table></div>'
   +(miss.length?'<div class="hintbox">Не хватает: '+miss.map(r=>esc(r.name)).join(', ')+' — списание выполнено только по доступным позициям.</div>':'');
  OPS.applyConsume(rows.filter(r=>r.ok),'Программа '+g('prog').value,'Лаборатория');render();toast('Списание проведено',true);return;}
});
document.addEventListener('dragstart',e=>{const r=e.target.closest('[data-drag]');if(!r)return;dragId=r.dataset.drag;r.classList.add('dragging');e.dataTransfer.effectAllowed='move';try{e.dataTransfer.setData('text/plain',dragId)}catch{}});
document.addEventListener('dragend',e=>{$$('.dragging').forEach(x=>x.classList.remove('dragging'));$$('.dragover').forEach(x=>x.classList.remove('dragover'));$$('.kcol.over').forEach(x=>x.classList.remove('over'));dragId=null;});
document.addEventListener('dragover',e=>{const col=e.target.closest('[data-drop]');if(col){e.preventDefault();col.classList.add('over');return;}
 const row=e.target.closest('[data-row]');if(row&&dragId&&ui.tab==='batches'){e.preventDefault();row.classList.add('dragover');}});
document.addEventListener('dragleave',e=>{const row=e.target.closest('[data-row]');if(row)row.classList.remove('dragover');const col=e.target.closest('[data-drop]');if(col)col.classList.remove('over');});
document.addEventListener('drop',e=>{
 const col=e.target.closest('[data-drop]');
 if(col&&dragId){e.preventDefault();snap('перенос карточки');const r=DB.defects.find(x=>x.id===dragId);if(r&&r.status!==col.dataset.drop){r.status=col.dataset.drop;save();render();toast('Перенесено: '+col.dataset.drop,true);}else render();return;}
 const row=e.target.closest('[data-row]');
 if(row&&dragId&&ui.tab==='batches'){e.preventDefault();const to=row.dataset.row;if(to!==dragId){snap('порядок строк');
  const a=DB.batches.findIndex(x=>x.id===dragId),b=DB.batches.findIndex(x=>x.id===to);const[m]=DB.batches.splice(a,1);DB.batches.splice(b,0,m);
  ui.sort='manual';LS.set('ui',ui);save();render();toast('Порядок изменён',true);}else render();}
});
document.addEventListener('keydown',e=>{if(e.key==='Escape')closeDrawer();});
$('#tabs').addEventListener('click',e=>{const b=e.target.closest('button[data-t]');if(!b)return;ui.tab=b.dataset.t;sel.clear();LS.set('ui',ui);render();});
async function gate(){try{const j=await(await fetch('/api/me')).json();csrf=j.csrf||'';$('#gate').hidden=!!j.auth;$('#app').hidden=!j.auth;if(j.auth)render();}catch{$('#err').textContent='Сервер недоступен';}}
$('#lf').onsubmit=async e=>{e.preventDefault();const r=await fetch('/api/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:$('#u').value,pass:$('#p').value})});if(r.ok)gate();else $('#err').textContent=r.status===429?'Слишком много попыток':'Неверный логин или пароль';};
gate();
EOF

for f in public/assets/opsdata.js public/assets/opscharts.js public/assets/ops.js public/assets/studio.js; do
  node --check "$f" && echo "✓ $f"
done
echo "=== ЖУРНАЛ ПАРТИЙ · БРАК · СКЛАД · KPI УСТАНОВЛЕНЫ ==="
echo "Перезапуск: pkill -f dev-server.mjs ; node dev-server.mjs"
echo "Адрес: http://localhost:8080/studio"
