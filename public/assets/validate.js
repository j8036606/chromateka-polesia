import {norm,CHEM} from './pdata.js';
export const DEFAULTS={maxTemp:140,maxGrad:3,minMigration:10,
 minMig:{light:10,medium:14,dark:15,black:20},
 minFix:{light:20,medium:40,dark:60,black:70},
 minDose:{light:15,medium:24,dark:35,black:40},
 minAlkaliDose:10,minSoftDose:5,minSoap:{light:1,medium:1,dark:1,black:2},
 enforcePumpStop:true,soapMin:95,soapMax:98};
export function validate(p,cfg=DEFAULTS){
 const S=norm(p),F=[];
 const add=(code,sev,n,msg,fix)=>F.push({code,sev,n,msg,fix});
 const idx=f=>S.findIndex(f);
 if(S[0]?.fn!=='start')add('R01','error',S[0]?.n,'Первый шаг должен быть «Старт программы»');
 if(S[S.length-1]?.fn!=='end')add('R02','error',S[S.length-1]?.n,'Последний шаг должен быть «Конец программы»');
 if(p.pb&&p.pb[1])add('R03','error',1,'К «Старту» привязано наполнение ПБ: системный шаг подтверждается автоматически и оборвёт параллельную функцию',pp=>{delete pp.pb[1];});
 S.forEach((s,i)=>{if(s.n!==i+1)add('R04','error',s.n,'Нарушена нумерация шагов (ожидается '+(i+1)+')');});
 const iDyeCall=idx(s=>s.fn==='call'&&s.chem==='dye');
 const dyeDose=iDyeCall>=0?S.find(s=>s.fn==='dose'&&s.n>S[iDyeCall].n):null;
 S.filter(s=>s.fn==='dose').forEach(s=>{
  if(s.grad>0)add('R05','error',s.n,'Дозирование с градиентом '+s.grad+' °C/мин при изотерме: должно быть ЛИНЕЙНЫМ (градиент 0)',pp=>{const t=pp.steps.find(x=>x[0]==='D'&&x[1]===s.n);t[5]=0;});
  const isSoft=S.some(c=>c.fn==='call'&&c.chem==='softener'&&c.n<s.n)&&s.temp<=45;
  if(isSoft){
   if(s.min<cfg.minSoftDose)add('R25','error',s.n,'Мягчитель дозируется '+s.min+' мин — слишком быстро для равномерного осаждения; нужно ≥'+cfg.minSoftDose+' мин линейно',pp=>{const t=pp.steps.find(x=>x[0]==='D'&&x[1]===s.n);t[3]=8;t[5]=0;});
  }else if(dyeDose&&s.n===dyeDose.n){
   const min=cfg.minDose[p.tone]||15;
   if(s.min<min)add('R21','warn',s.n,'Дозирование красителя '+s.min+' мин короче нормы для тона ('+min+' мин)');
  }else{
   if(s.min<cfg.minAlkaliDose)add('R21','warn',s.n,'Щёлочь дозируется '+s.min+' мин — минимум '+cfg.minAlkaliDose+' мин линейно, иначе шок волокна и неравномерность');
  }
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
 const iSalt=idx(s=>s.fn==='call'&&s.chem==='salt'),iDye=iDyeCall,iAlk=idx(s=>s.fn==='call'&&(s.chem==='soda'||s.chem==='caustic'));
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
 });
 drains.forEach(d=>{
  const i=idx(x=>x.n===d.n);
  let prev=null;for(let j=i-1;j>=0;j--){if(S[j].fn==='temp'){prev=S[j];break;}if(S[j].fn==='transfer')break;}
  let next=null;for(let j=i+1;j<S.length;j++){if(S[j].fn==='transfer'){next=S[j];break;}if(S[j].fn==='temp')break;}
  if(prev&&next&&prev.temp>80&&next.temp<=45)add('R19','warn',d.n,'Слив ванны '+prev.temp+' °C и сразу заправка '+next.temp+' °C — тепловой удар по волокну и аппарату. Добавьте охлаждение до 70–75 °C или поднимите температуру заправки');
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
export const RULES=[['R01','Старт первым шагом'],['R02','Конец последним шагом'],['R03','Нет параллелей у «Старта»'],['R04','Сквозная нумерация'],['R05','Линейное дозирование'],['R06','Щёлочь в свежей воде'],['R07','Порядок соль→краситель→щёлочь'],['R08','Миграция по тону (бирюза)'],['R09','Полный слив перед нейтрализацией'],['R10','Полный финальный слив'],['R11','Выдержка задана'],['R12','Насос СТОП на сливе'],['R13','Мыловка 95–98 °C'],['R15','Градиент в пределах'],['R16','Температура в паспорте'],['R17','Температура перекачки ↔ ПБ'],['R18','Фиксация по тону'],['R19','Нет теплового удара при заправке'],['R20','Единицы объёма'],['R21','Время дозирования по тону и щёлочи'],['R22','Мягчитель только в свежей воде'],['R23','Нет дублирующихся блоков'],['R25','Мягчитель дозируется ≥5 мин'],['R26','Полный слив и нейтрализация перед мягчителем'],['R27','Двойная мыловка для >6 %']];
