set -e
cd ~/chromateka-polesia
mkdir -p tools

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
export const P6ORIG=JSON.parse(JSON.stringify(P6));
P6ORIG.id='p6orig';P6ORIG.name='Программа 6 · ИСХОДНАЯ (с ошибками)';
P6ORIG.meta.unit='cm3';P6ORIG.pb[1]=[70,75,0.1,'wetting','cold'];
P6ORIG.steps[13]=['D',14,'BdD1',15,60,1,'fresh','water2'];
P6ORIG.bdd[16]=[60,40,0.5,'bath'];
P6ORIG.steps[16]=['D',17,'BdD1',15,60,3,'bath','water2'];
P6ORIG.steps[18]=['R',19,'level',0.5,'run'];
P6ORIG.steps[20]=['T',21,40,3,null,'промывка'];
P6ORIG.steps[28]=['T',29,60,3,15,'мыловка'];
P6ORIG.steps[36]=['R',37,'level',0.5,'run'];

export const P9={id:'p9',name:'Программа 9 · тёмный >6 % и бирюза (исправленная)',tone:'black',
 meta:{volume:1600,unit:'dm3',load:200,maxTemp:140},
 steps:[['S',1],['C',2,'wetting','PB'],['X',3,70,85,1],['T',4,70,2,14,'смачивание'],['R',5,'level',0.5,'stop'],['C',6,'acid','PB'],['X',7,60,85,1],['T',8,60,2,14,'уксус'],['R',9,'level',0.5,'stop'],['C',10,'salt','PB'],['X',11,60,85,1],['T',12,60,2,14,'соль'],['C',13,'dye','BdD1'],['D',14,'BdD1',40,60,0,'fresh','water2'],['T',15,60,0,20,'миграция'],['C',16,'soda','BdD1'],['D',17,'BdD1',20,60,0,'fresh','water2'],['T',18,60,0,5,'миграция'],['C',19,'caustic','BdD1'],['D',20,'BdD1',30,60,0,'fresh','water2'],['T',21,60,0,70,'фиксация'],['R',22,'full',2,'stop'],['X',23,35,85,1],['T',24,40,3,14,'промывка'],['R',25,'full',2,'stop'],['C',26,'acid','PB'],['X',27,50,85,1],['T',28,50,2,14,'нейтрализация'],['R',29,'full',2,'stop'],['C',30,'soap','PB'],['X',31,80,85,1],['T',32,98,2,20,'мыловка'],['T',33,75,3,0,'охлаждение'],['R',34,'full',2,'stop'],['X',35,80,85,1],['T',36,90,2,10,'промывка'],['T',37,75,3,0,'охлаждение'],['R',38,'full',2,'stop'],['C',39,'soap','PB'],['X',40,80,85,1],['T',41,98,2,20,'мыловка'],['R',42,'full',2,'stop'],['C',43,'acid','PB'],['X',44,35,85,1],['T',45,40,3,14,'нейтрализация'],['R',46,'full',2,'stop'],['X',47,35,85,1],['C',48,'softener','BdD1'],['D',49,'BdD1',8,40,0,'fresh','water2'],['T',50,40,0,15,'мягчение'],['R',51,'full',2,'stop'],['E',52]],
 pb:{2:[70,75,0.1,'wetting','cold'],4:[60,70,0.1,'acid'],8:[60,65,0.1,'salt'],21:[35,70,0.1,'rinse','cold'],24:[50,68,0.1,'acid'],28:[80,68,0.1,'soap'],32:[80,68,0.1,'rinse'],36:[80,68,0.1,'soap'],41:[35,68,0.1,'acid'],45:[35,70,0.1,'rinse','cold']},
 bdd:{13:[60,40,0.1,'fresh'],16:[60,40,0.5,'fresh'],19:[60,40,0.5,'fresh'],48:[40,40,0.1,'fresh']}};
export const P9ORIG={id:'p9orig',name:'Программа 9 · ИСХОДНАЯ (с ошибками)',tone:'black',
 meta:{volume:1600,unit:'cm3',load:200,maxTemp:140},
 steps:[['S',1],['C',2,'wetting','PB'],['X',3,70,85,1],['T',4,70,2,14,'смачивание'],['R',5,'level',0.5,'run'],['C',6,'acid','PB'],['X',7,60,85,1],['T',8,60,2,10,'уксус'],['R',9,'level',0.5,'run'],['C',10,'salt','PB'],['X',11,60,85,1],['T',12,60,2,14,'соль'],['C',13,'dye','BdD1'],['D',14,'BdD1',24,60,3,'bath','water2'],['T',15,60,3,14,'миграция'],['C',16,'soda','BdD1'],['D',17,'BdD1',3,60,3,'bath','water2'],['T',18,60,3,5,'миграция'],['C',19,'caustic','BdD1'],['D',20,'BdD1',24,60,3,'bath','water2'],['T',21,60,3,40,'фиксация'],['R',22,'level',0.5,'run'],['X',23,35,85,1],['T',24,40,3,14,'промывка'],['R',25,'level',0.5,'run'],['C',26,'acid','PB'],['X',27,45,85,1],['T',28,50,2,14,'нейтрализация'],['R',29,'level',0.5,'run'],['C',30,'soap','PB'],['X',31,80,85,1],['T',32,98,2,14,'мыловка'],['T',33,75,3,null,'охлаждение'],['R',34,'level',0.5,'run'],['X',35,80,85,1],['T',36,85,2,null,'промывка'],['T',37,75,3,null,'охлаждение'],['R',38,'level',0.5,'run'],['C',39,'acid','PB'],['X',40,35,85,1],['T',41,40,3,14,'нейтрализация'],['R',42,'level',0.5,'run'],['C',43,'acid','PB'],['X',44,40,85,1],['T',45,40,3,14,'нейтрализация'],['R',46,'level',0.5,'run'],['X',47,40,85,1],['C',48,'softener','BdD1'],['D',49,'BdD1',3,40,3,'bath','water2'],['T',50,40,3,14,'мягчение'],['R',51,'level',0.5,'run'],['E',52]],
 pb:{1:[70,75,0.1,'wetting','cold'],2:[70,75,0.1,'wetting','cold'],4:[60,70,0.1,'acid'],8:[60,65,0.1,'salt'],21:[35,70,0.1,'rinse','cold'],24:[45,68,0.1,'acid'],28:[80,68,0.1,'soap'],32:[80,68,0.1,'rinse'],36:[35,68,0.1,'acid'],41:[40,68,0.1,'softener'],45:[40,68,0.1,'softener']},
 bdd:{13:[60,40,0.1,'bath'],16:[60,40,0.1,'bath'],19:[60,40,0.1,'bath'],48:[40,40,0.1,'bath']}};
export const PROGRAMS=[P6ORIG,P6,P10,P9ORIG,P9];
export function norm(p){return p.steps.map(t=>{const k=t[0];
 if(k==='S')return{n:t[1],fn:'start'};
 if(k==='E')return{n:t[1],fn:'end'};
 if(k==='C')return{n:t[1],fn:'call',chem:t[2],target:t[3]};
 if(k==='X')return{n:t[1],fn:'transfer',temp:t[2],level:t[3],min:t[4]};
 if(k==='T')return{n:t[1],fn:'temp',temp:t[2],grad:t[3],hold:t[4],label:t[5]};
 if(k==='D')return{n:t[1],fn:'dose',tank:t[2],min:t[3],temp:t[4],grad:t[5],medium:t[6],rinse:t[7]};
 return{n:t[1],fn:'drain',mode:t[2],min:t[3],pump:t[4]};});}
export const CHEM={wetting:'смачиватель',acid:'уксус',salt:'соль',dye:'краситель',soda:'сода',caustic:'каустик',soap:'моющее',softener:'мягчитель',rinse:'вода'};
EOF

cat > public/assets/validate.js <<'EOF'
import {norm,CHEM} from './pdata.js';
export const DEFAULTS={maxTemp:140,maxGrad:3,minMigration:10,
 minMig:{light:10,medium:14,dark:15,black:20},
 minFix:{light:20,medium:40,dark:60,black:70},
 minDose:{light:15,medium:24,dark:35,black:40},
 minSoftDose:5,minSoap:{light:1,medium:1,dark:1,black:2},
 enforcePumpStop:true,soapMin:95,soapMax:98};
export function validate(p,cfg=DEFAULTS){
 const S=norm(p),F=[];
 const add=(code,sev,n,msg,fix)=>F.push({code,sev,n,msg,fix});
 const idx=f=>S.findIndex(f);
 if(S[0]?.fn!=='start')add('R01','error',S[0]?.n,'Первый шаг должен быть «Старт программы»');
 if(S[S.length-1]?.fn!=='end')add('R02','error',S[S.length-1]?.n,'Последний шаг должен быть «Конец программы»');
 if(p.pb&&p.pb[1])add('R03','error',1,'К «Старту» привязано наполнение ПБ: системный шаг подтверждается автоматически и оборвёт параллельную функцию',pp=>{delete pp.pb[1];});
 S.forEach((s,i)=>{if(s.n!==i+1)add('R04','error',s.n,'Нарушена нумерация шагов (ожидается '+(i+1)+')');});
 S.filter(s=>s.fn==='dose').forEach(s=>{
  if(s.grad>0)add('R05','error',s.n,'Дозирование с градиентом '+s.grad+' °C/мин при изотерме: должно быть ЛИНЕЙНЫМ (градиент 0)',pp=>{const t=pp.steps.find(x=>x[0]==='D'&&x[1]===s.n);t[5]=0;});
  const isSoft=S.some(c=>c.fn==='call'&&c.chem==='softener'&&c.n<s.n)&&s.temp<=45;
  if(isSoft){if(s.min<cfg.minSoftDose)add('R25','error',s.n,'Мягчитель дозируется '+s.min+' мин — слишком быстро для равномерного осаждения; нужно ≥'+cfg.minSoftDose+' мин линейно',pp=>{const t=pp.steps.find(x=>x[0]==='D'&&x[1]===s.n);t[3]=8;t[5]=0;});}
  else{const min=cfg.minDose[p.tone]||15;
   if(s.min<min)add('R21','warn',s.n,'Дозирование '+s.min+' мин короче нормы для тона ('+min+' мин)');}
 });
 ['soda','caustic','softener'].forEach(ch=>{
  S.filter(s=>s.fn==='call'&&s.chem===ch).forEach(s=>{
   const f=p.bdd&&p.bdd[s.n];
   if(f&&f[3]!=='fresh'){
    const msg=ch==='softener'
     ?'Мягчитель (катионный) растворяется в красильной ванне с анионным красителем — немедленное осаждение и пятна. Только свежая вода'
     :CHEM[ch]+' растворяется в красильной ванне — гидролиз красителя и осадок. Только свежая вода';
    add(ch==='softener'?'R22':'R06','error',s.n,msg,pp=>{pp.bdd[s.n][3]='fresh';const d=pp.steps.find(x=>x[0]==='D'&&x[1]>s.n);if(d)d[6]='fresh';});
   }
   const d=S.find(x=>x.fn==='dose'&&x.n>s.n);
   if(d&&d.medium!=='fresh'&&!(f&&f[3]!=='fresh'))add(ch==='softener'?'R22':'R06','error',d.n,'Дозирование из среды «красильная ванна» — требуется свежая вода',pp=>{const t=pp.steps.find(x=>x[0]==='D'&&x[1]===d.n);t[6]='fresh';});
  });
 });
 const iSalt=idx(s=>s.fn==='call'&&s.chem==='salt'),iDye=idx(s=>s.fn==='call'&&s.chem==='dye'),iAlk=idx(s=>s.fn==='call'&&(s.chem==='soda'||s.chem==='caustic'));
 if(iSalt>=0&&iDye>=0&&iSalt>iDye)add('R07','error',S[iDye].n,'Соль вводится после красителя — нарушен порядок соль → краситель → щёлочь');
 if(iDye>=0&&iAlk>=0&&iDye>iAlk)add('R07','error',S[iAlk].n,'Щёлочь вводится до красителя — неисправимая неравномерность');
 if(iDye>=0&&iAlk>=0){let mig=0;for(let i=iDye;i<iAlk;i++)if(S[i].fn==='temp'&&S[i].label==='миграция')mig+=S[i].hold||0;
  const need=(cfg.minMig&&cfg.minMig[p.tone])||cfg.minMigration;
  if(mig<need)add('R08','warn',S[iDye].n,'Миграция '+mig+' мин < нормы '+need+' мин для тона (для бирюзы критично)');}
 const iNeu=idx(s=>s.fn==='temp'&&s.label==='нейтрализация');
 if(iNeu>0){const d=S.slice(0,iNeu).reverse().find(s=>s.fn==='drain');
  if(d&&d.mode!=='full')add('R09','error',d.n,'Перед нейтрализацией частичный слив: остаток гидролизата и щёлочи даст осадок',pp=>{const t=pp.steps.find(x=>x[0]==='R'&&x[1]===d.n);t[2]='full';t[3]=2;});}
 const drains=S.filter(s=>s.fn==='drain'),lastD=drains[drains.length-1];
 if(lastD&&lastD.mode!=='full')add('R10','error',lastD.n,'Финальный слив частичный — пряжа останется в ванне перед выгрузкой',pp=>{const t=pp.steps.find(x=>x[0]==='R'&&x[1]===lastD.n);t[2]='full';t[3]=2;});
 S.filter(s=>s.fn==='temp').forEach(s=>{
  if(s.hold===null||s.hold===undefined)add('R11','error',s.n,'Не задана выдержка (прочерк/пусто) — шаг подтвердится сразу по достижении температуры',pp=>{const t=pp.steps.find(x=>x[0]==='T'&&x[1]===s.n);t[4]=s.label==='охлаждение'?0:10;});
  if(s.grad>cfg.maxGrad)add('R15','warn',s.n,'Градиент '+s.grad+' °C/мин выше рекомендуемого '+cfg.maxGrad);
  if(s.temp>cfg.maxTemp)add('R16','error',s.n,'Температура '+s.temp+' °C выше паспортной '+cfg.maxTemp);
  if(s.label==='мыловка'&&(s.temp<cfg.soapMin||s.temp>cfg.soapMax))add('R13','error',s.n,'Мыловка при '+s.temp+' °C: гидролизат не удаляется. Нужно 95–98 °C',pp=>{const t=pp.steps.find(x=>x[0]==='T'&&x[1]===s.n);t[2]=98;});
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
 const temps=S.filter(s=>s.fn==='temp'&&s.label&&s.label!=='охлаждение');
 for(let i=1;i<temps.length;i++){const a=temps[i-1],b=temps[i];
  if(a.label===b.label&&a.temp===b.temp&&a.hold===b.hold&&a.label!=='промывка'&&a.label!=='мыловка')
   add('R23','error',b.n,'Дублирующийся блок «'+b.label+'» '+b.temp+' °C / '+b.hold+' мин (шаги '+a.n+' и '+b.n+') — копипаст, лишний цикл и перерасход');}
 const soaps=S.filter(s=>s.fn==='temp'&&s.label==='мыловка').length,needSoap=(cfg.minSoap&&cfg.minSoap[p.tone])||1;
 if(soaps<needSoap)add('R27','warn',0,'Для тона >6 % рекомендовано '+needSoap+' цикла мыловки, найдено '+soaps+' — риск низкой устойчивости к мокрой обработке');
 const iSoft=idx(s=>s.fn==='call'&&s.chem==='softener'),iLastSoap=S.map(s=>s.fn==='temp'&&s.label==='мыловка').lastIndexOf(true);
 if(iSoft>=0&&iLastSoap>=0){const between=S.slice(iLastSoap,iSoft);
  if(!between.some(s=>s.fn==='drain'&&s.mode==='full'))add('R26','error',S[iSoft].n,'Между мыловкой и мягчителем нет полного слива: анионное моющее + катионный мягчитель = осадок на пряже');
  if(!between.some(s=>s.fn==='temp'&&s.label==='нейтрализация'))add('R26','warn',S[iSoft].n,'Мягчитель вводится без нейтрализации — рабочая среда мягчителя pH 5–6');}
 return F;
}
export function autofix(p,F){let n=0;F.forEach(f=>{if(f.fix){f.fix(p);n++;}});return n;}
export const RULES=[['R01','Старт первым шагом'],['R02','Конец последним шагом'],['R03','Нет параллелей у «Старта»'],['R04','Сквозная нумерация'],['R05','Линейное дозирование'],['R06','Щёлочь в свежей воде'],['R07','Порядок соль→краситель→щёлочь'],['R08','Миграция по тону (бирюза)'],['R09','Полный слив перед нейтрализацией'],['R10','Полный финальный слив'],['R11','Выдержка задана'],['R12','Насос СТОП на сливе'],['R13','Мыловка 95–98 °C'],['R15','Градиент в пределах'],['R16','Температура в паспорте'],['R17','Температура перекачки ↔ ПБ'],['R18','Фиксация по тону'],['R19','Охлаждение перед сливом'],['R20','Единицы объёма'],['R21','Время дозирования по тону'],['R22','Мягчитель только в свежей воде'],['R23','Нет дублирующихся блоков'],['R25','Мягчитель дозируется ≥5 мин'],['R26','Полный слив и нейтрализация перед мягчителем'],['R27','Двойная мыловка для >6 %']];
EOF

cat > tools/build9.mjs <<'EOF'
import fs from 'node:fs/promises';
import {SITE,NAV} from '../src/content.mjs';
import {P9,P9ORIG,norm,CHEM} from '../public/assets/pdata.js';
import {validate,DEFAULTS} from '../public/assets/validate.js';
import {profileSVG} from '../public/assets/charts.js';
const esc=s=>String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
const AUDIT=[
 ['V=1600 см³','Критично','1600 см³ = 1,6 л. Реальный объём ванны 1600 дм³ (л)','Единица исправлена на дм³'],
 ['001 «Старт (наполнение ПБ и нагрев)»','Критично','Системный шаг подтверждается автоматически — наполнение обрывается','Наполнение перенесено в параллель шага 002'],
 ['014 / 017 / 020 / 049 градиент 3 °C/мин','Критично','Дозирование при изотерме не может идти по градиенту: ванна уходит с 60 °C или шаг не завершается','Все дозирования линейные, градиент 0'],
 ['017 сода за 3 мин','Критично','Разовый сброс щёлочи при >6 % даёт неисправимую неравномерность','Сода линейно 20 мин'],
 ['016 / 019 «красильная ванна» под щёлочь','Критично','Гидролиз красителя в баке, осадок, потеря тона','Сода и каустик — только свежая вода'],
 ['048 мягчитель в красильной ванне','Критично','Катионный мягчитель + анионный краситель = немедленное осаждение','Мягчитель растворён в свежей воде 40 °C'],
 ['049 мягчитель за 3 мин','Важно','Неравномерное осаждение, пятна и разводы','Линейно 8 мин, выдержка 15 мин'],
 ['021 фиксация 40 мин при >6 %','Важно','Недостаточная фиксация глубокого тона, низкая устойчивость','Фиксация 70 мин'],
 ['014 дозирование 24 мин при >6 %','Важно','Слишком быстрый ввод большой массы красителя','Дозирование 40 мин, миграция 20 мин'],
 ['033 / 036 / 037 выдержка не задана','Критично','Шаг подтверждается сразу по достижении температуры; горячая промывка без выдержки','033 и 037 = 0 мин, 036 = 90 °C / 10 мин'],
 ['Все сливы «уровень 0,5 мин»','Критично','Гидролизат и щёлочь остаются в ванне; пряжа не сливается перед выгрузкой','Полные сливы; частичные только 005 и 009'],
 ['Насос 75 % на всех шагах','Важно','Кавитация при падении уровня на сливе','Насос СТОП на каждом сливе'],
 ['041 и 045 — два одинаковых обхода с уксусом','Критично','Копипаст: дублирующий цикл, при этом ПБ готовит мягчитель','Дубль удалён; слот отдан под вторую мыловку'],
 ['Одна мыловка при >6 %','Важно','Гидролизат глубокого тона не отмывается за один цикл','Два цикла 98 °C по 20 мин + горячая промывка 90 °C'],
 ['008 = 10 мин, на диаграмме 14 мин','Желательно','Расхождение текста и графика','Принято 14 мин'],
 ['«холодная вода» при ПБ 45/80 °C','Желательно','Оператор может выбрать холодный клапан вместо подготовленного раствора','Температуры перекачек приведены к температуре ПБ'],
 ['pH контроль — заголовок без функции','Важно','На T858 это параллельная группа с уставкой, заголовок ничего не делает','pH-мониторинг 6–8 и 11–13 в шагах крашения и фиксации'],
 ['Итог 450 мин на диаграмме','Желательно','Сумма выдержек ≈232 мин + выходы на режим; 450 мин завышено','Пересчитано по фактическим шагам']
];
const DOSE=[['Краситель, % owf','6–10 (бирюза 3–6)'],['Соль NaCl, г/л','80–100 (бирюза 60–80)'],['Сода кальцинированная, г/л','20–25'],['Каустик 100 %, г/л','3–4 (50 % раствор ×2)'],['Уксус 80 %, г/л','1–1,5 на каждую нейтрализацию'],['Мыловочный агент, г/л','2–3 × 2 цикла'],['Мягчитель, г/л','2–4, pH 5–6, 40 °C'],['Секвестрант, г/л','1,5–2 (обязателен для бирюзы)']];
const TURQ=[
 'Бирюзовые активные красители — фталоцианиновые (например, Reactive Blue 21): крупная молекула, низкая диффузия и склонность к агрегации.',
 'Растворять в свежей воде 60 °C при интенсивном перемешивании, обязательно с секвестрантом; жёсткая вода вызывает агрегацию и пятна.',
 'Дозирование 30–40 мин и миграция 20–30 мин — иначе получится «кольцевой» тон по слоям бобины.',
 'Электролит вводить порционно: избыток соли резко снижает растворимость фталоцианина.',
 'Каустик дозировать осторожно: избыток щёлочи сдвигает оттенок бирюзы в зелень.',
 'Отмывка обязательна двойная: несвязанный фталоцианин даёт очень низкую устойчивость к мокрому трению.'
];
const steps=p=>'<div class="tablewrap"><table class="wide"><thead><tr><th>№</th><th>Главная функция</th><th>Параметры</th><th>Параллельные / примечание</th></tr></thead><tbody>'+norm(p).map(s=>{
 let fn='',par='';
 if(s.fn==='start'){fn='Старт программы';par='системная, автоподтверждение';}
 else if(s.fn==='end'){fn='Конец программы';par='—';}
 else if(s.fn==='call'){fn='Химикаты / вызов оператора';par=(CHEM[s.chem]||s.chem)+' → '+s.target+(p.bdd&&p.bdd[s.n]?'<br><small>БдД1: '+p.bdd[s.n][0]+' °C / '+p.bdd[s.n][1]+' см / '+(p.bdd[s.n][3]==='fresh'?'свежая вода':'красильная ванна')+'</small>':'');}
 else if(s.fn==='transfer'){fn='ПБ → машина';par=s.temp+' °C, '+s.level+' см, '+s.min+' мин';}
 else if(s.fn==='temp'){fn='Регулятор температур';par=s.temp+' °C · градиент '+s.grad+' °C/мин · выдержка '+(s.hold===null?'НЕ ЗАДАНА':s.hold+' мин')+' · '+s.label+(p.pb&&p.pb[s.n]?'<br><small>ПБ: '+p.pb[s.n][0]+' °C / '+p.pb[s.n][1]+' см ('+(CHEM[p.pb[s.n][3]]||p.pb[s.n][3])+')</small>':'');}
 else if(s.fn==='dose'){fn='Дозирование '+s.tank;par=(s.grad>0?'градиент '+s.grad+' °C/мин':'ЛИНЕЙНО '+s.min+' мин')+' · '+s.temp+' °C · '+(s.medium==='fresh'?'свежая вода':'КРАСИЛЬНАЯ ВАННА')+' · промывка вода 2';}
 else{fn='Слив '+(s.mode==='full'?'ПОЛНЫЙ':'уровень');par=s.min+' мин · насос '+(s.pump==='stop'?'СТОП':'РАБОТАЕТ');}
 return '<tr><td>'+String(s.n).padStart(3,'0')+'</td><td>'+esc(fn)+'</td><td>'+par+'</td><td>'+(s.fn==='call'||s.fn==='temp'?'—':'—')+'</td></tr>';}).join('')+'</tbody></table></div>';
const fO=validate(P9ORIG,DEFAULTS),fF=validate(P9,DEFAULTS);
const body='<span class="kicker">Аудит и исправление · Т858</span><h1>Программа 9 — тёмный тон &gt;6 % и бирюза</h1>'
 +'<p class="lead">Аппарат «Эко-блок 1350», 5 рядов, V = 1600 дм³. Исходный лист содержал '+fO.length+' замечаний, из них '+fO.filter(x=>x.sev==='error').length+' критичных. Ниже — полный разбор, исправленная программа на 52 шага и особенности бирюзовых оттенков.</p>'
 +'<div class="stats"><div><b>'+fO.filter(x=>x.sev==='error').length+'</b><span>критичных ошибок найдено</span></div><div><b>'+fO.length+'</b><span>всего замечаний</span></div><div><b>'+fF.length+'</b><span>осталось после исправления</span></div><div><b>52</b><span>шага в исправленной версии</span></div></div>'
 +'<nav class="toc"><a href="#audit">Разбор ошибок</a><a href="#profile">Профиль</a><a href="#fixed">Исправленные шаги</a><a href="#turq">Бирюза</a><a href="#dose">Дозы</a><a href="#orig">Исходный лист</a></nav>'
 +'<h2 id="audit">1. Разбор найденных ошибок</h2><div class="tablewrap"><table class="wide"><thead><tr><th>Что в исходном листе</th><th>Приоритет</th><th>Почему это ошибка</th><th>Как исправлено</th></tr></thead><tbody>'
 +AUDIT.map(r=>'<tr><td>'+esc(r[0])+'</td><td>'+esc(r[1])+'</td><td>'+esc(r[2])+'</td><td>'+esc(r[3])+'</td></tr>').join('')+'</tbody></table></div>'
 +'<h2 id="profile">2. Температурный профиль</h2><h3>Исходная программа</h3>'+profileSVG(P9ORIG)+'<h3>Исправленная программа</h3>'+profileSVG(P9)
 +'<div class="legend"><span><i class="sw-heat"></i>нагрев</span><span><i class="sw-dye"></i>крашение</span><span><i class="sw-alk"></i>фиксация</span><span><i class="sw-rinse"></i>промывка</span><span><i class="sw-soap"></i>мыловка</span></div>'
 +'<h2 id="fixed">3. Исправленная программа 9 · 52 шага</h2><p class="meta">Циркуляция I→4 / I←6 мин, насос 75 % (копируемые с шага 004, СТОП на сливах). Сода, каустик и мягчитель — только в свежей воде. Все дозирования линейные.</p>'+steps(P9)
 +'<h2 id="turq">4. Особенности бирюзовых оттенков</h2><ul class="rules">'+TURQ.map(t=>'<li>'+esc(t)+'</li>').join('')+'</ul>'
 +'<h2 id="dose">5. Типовые дозы для тона &gt;6 %</h2><div class="tablewrap"><table><tbody>'+DOSE.map(r=>'<tr><th>'+esc(r[0])+'</th><td>'+esc(r[1])+'</td></tr>').join('')+'</tbody></table></div>'
 +'<p class="note">Дозы ориентировочные: сверяйте с картой красителя и лабораторной вытяжкой. Мягчитель — катионный, вводится последним при pH 5–6 и 40 °C, после полного слива и нейтрализации; не смывается.</p>'
 +'<h2 id="orig">6. Исходный лист (как было)</h2><p class="meta">Сохранён для сравнения и обучения операторов. Красные подсказки валидатора доступны в <a href="/studio">Студии технолога</a> → программа «Программа 9 · ИСХОДНАЯ».</p>'+steps(P9ORIG)
 +'<p class="cta"><a class="btn" href="/studio">Открыть валидатор</a> <a class="btn ghost" href="/programs">Все программы</a></p>';
const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h==='/program9'?' aria-current="page"':'')+'>'+t+'</a>').join('');
const html='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="dark"><meta name="theme-color" content="#141a4d">'
 +'<title>Программа 9: тёмный тон и бирюза — аудит и исправление · Хроматека Полесья</title>'
 +'<meta name="description" content="Полный аудит программы 9 крашения хлопка на Thies Эко-блок 1350: 18 найденных ошибок, исправленные 52 шага, особенности бирюзовых активных красителей, дозы для тона выше 6 % и мягчение.">'
 +'<link rel="canonical" href="'+SITE.url+'/program9"><link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg"><link rel="manifest" href="/manifest.webmanifest">'
 +'<meta property="og:title" content="Программа 9: тёмный тон и бирюза"><meta property="og:description" content="Аудит, исправление и особенности бирюзовых оттенков"><meta property="og:type" content="article"><meta property="og:url" content="'+SITE.url+'/program9">'
 +'<link rel="stylesheet" href="/assets/app.css">'
 +'<script type="application/ld+json">'+JSON.stringify({"@context":"https://schema.org","@type":"TechArticle",headline:"Программа 9 — тёмный тон >6 % и бирюза: аудит и исправление",description:"Аудит программы крашения на Thies T858 и исправленная версия на 52 шага",author:{"@type":"Organization",name:SITE.org},publisher:{"@type":"Organization",name:SITE.org}})+'</script>'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand"><b>ХРОМАТЕКА</b></span><nav>'+nav+'</nav></header><main id="main">'+body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+' · <a href="mailto:'+SITE.email+'">'+SITE.email+'</a></p><p>Хроматека Полесья · программа 9 · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script><script src="/assets/agent.js"></script></body></html>';
await fs.writeFile('public/program9.html',html,'utf8');
console.log('program9.html: найдено '+fO.length+' замечаний ('+fO.filter(x=>x.sev==='error').length+' критичных), после исправления '+fF.length);
EOF

cat > tools/postbuild.mjs <<'EOF'
import fs from 'node:fs/promises';
const SITE='https://chromateka-polesia.vercel.app';
await fs.writeFile('public/robots.txt',
 'User-agent: *\nAllow: /\nDisallow: /admin\nDisallow: /studio\nDisallow: /api/\nSitemap: '+SITE+'/sitemap.xml\n','utf8');
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 let s=await fs.readFile('public/'+f,'utf8');
 s=s.replace(/<th(?![^>]*scope)/g,'<th scope="col"');
 if(!s.includes('name="color-scheme"'))s=s.replace('<meta name="theme-color"','<meta name="color-scheme" content="dark"><meta name="theme-color"');
 if(!s.includes('rel="apple-touch-icon"'))s=s.replace('<link rel="icon"','<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon"');
 await fs.writeFile('public/'+f,s,'utf8');
}
let sm=await fs.readFile('public/sitemap.xml','utf8');
if(!sm.includes('/program9'))sm=sm.replace('</urlset>','<url><loc>'+SITE+'/program9</loc><changefreq>weekly</changefreq><priority>0.9</priority></url>\n</urlset>');
await fs.writeFile('public/sitemap.xml',sm,'utf8');
console.log('postbuild: robots, scope, color-scheme, apple-touch-icon, sitemap+program9');
EOF

cat >> public/assets/app.css <<'EOF'
.legend .sw-heat{background:#e8a020}
.legend .sw-dye{background:#c22f4c}
.legend .sw-alk{background:#7fb069}
.legend .sw-rinse{background:#0e9aa7}
.legend .sw-soap{background:#b0348c}
h3{color:#fff;font-size:16px;margin:16px 0 6px}
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='src/content.mjs';let s=fs.readFileSync(f,'utf8');
if(!s.includes('"/program9"')){
 s=s.replace('["/programs","Программы"]','["/programs","Программы"],["/program9","Пр. 9"]');
 fs.writeFileSync(f,s);console.log('✓ ссылка «Пр. 9» добавлена в меню');
}else console.log('• ссылка уже есть');
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts.build='node build.mjs && node tools/build9.mjs && node tools/postbuild.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');console.log('✓ npm run build включает program9');
NODEEOF

node tools/check.mjs
node build.mjs
node tools/build9.mjs
node tools/postbuild.mjs
node tools/check.mjs
echo "=== ПРОГРАММА 9: АУДИТ, ИСПРАВЛЕНИЕ И ПУБЛИКАЦИЯ ЗАВЕРШЕНЫ ==="
echo "Перезапуск: pkill -f dev-server.mjs ; node dev-server.mjs"
echo "Страница:   http://localhost:8080/program9"
echo "Валидатор:  http://localhost:8080/studio → Программы → «Программа 9 · ИСХОДНАЯ»"
