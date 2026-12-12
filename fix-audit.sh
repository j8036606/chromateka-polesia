set -e
cd ~/chromateka-polesia

cat > tools/verify.mjs <<'EOF'
import fs from 'node:fs/promises';
const P='public/';
const dec=s=>s.replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&quot;/g,'"').replace(/&#39;/g,"'").replace(/&amp;/g,'&');
const need=['index.html','machines.html','recipes.html','programs.html','program9.html','lab.html','articles.html','calc.html','glossary.html','admin.html','studio.html','sitemap.xml','robots.txt','manifest.webmanifest','sw.js'];
let bad=0;
for(const f of need){
 try{await fs.access(P+f);console.log('OK   файл '+f);}
 catch{bad++;console.log('FAIL нет файла '+f);}
}
const raw=await fs.readFile(P+'programs.html','utf8');
const html=dec(raw);
const expect={p6:38,p10:46,p12:46,p9:52};
const parts=raw.split('<section class="prog-sec" id="').slice(1);
const got={};
for(const part of parts){
 const id=part.slice(0,part.indexOf('"'));
 got[id]=(part.match(/data-step=/g)||[]).length;
}
for(const id of Object.keys(expect)){
 const ok=got[id]===expect[id];
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'программа '+id+': шагов '+(got[id]||0)+' (ожидается '+expect[id]+')');
}
const total=Object.values(got).reduce((a,b)=>a+b,0);
console.log((total===182?'OK   ':'FAIL ')+'всего строк шагов: '+total+' (ожидается 182)');
for(const k of ['Пр. 6 — светлый','Пр. 10 — средний','Пр. 12 — тёмный','Пр. 9 — >6 % и бирюза','id="psearch"','steps-t','/program9']){
 const ok=html.includes(k);
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'элемент: '+k);
}
for(const f of (await fs.readdir(P)).filter(x=>x.endsWith('.html'))){
 const s=await fs.readFile(P+f,'utf8');
 if(/ style="/.test(s)){bad++;console.log('FAIL inline-style (CSP) '+f);}
 if(!/<html lang="ru">/.test(s)){bad++;console.log('FAIL lang '+f);}
}
const sm=await fs.readFile(P+'sitemap.xml','utf8');
for(const u of ['/programs','/program9']){
 const ok=sm.includes(u);
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'sitemap содержит '+u);
}
const {P9,P9ORIG}=await import('../public/assets/pdata.js');
const {validate,DEFAULTS}=await import('../public/assets/validate.js');
const fO=validate(P9ORIG,DEFAULTS),fF=validate(P9,DEFAULTS);
console.log('     пр.9 исходная: '+fO.length+' замечаний ('+fO.filter(x=>x.sev==='error').length+' критичных)');
if(fF.length){bad++;console.log('FAIL пр.9 исправленная: осталось '+fF.length+' замечаний');fF.forEach(x=>console.log('     '+x.code+' шаг '+x.n+': '+x.msg));}
else console.log('OK   пр.9 исправленная: замечаний нет');
console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nВСЁ В ПОРЯДКЕ: программы 6 / 10 / 12 / 9 на одной странице, 182 шага');
process.exit(bad?1:0);
EOF

cat > public/assets/validate.js <<'EOF'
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
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/pdata.js';
let s=fs.readFileSync(f,'utf8');
const before=s;
s=s.replace("['C',43,'acid','PB'],['X',44,35,85,1],['T',45,40,3,14,'нейтрализация']",
            "['C',43,'acid','PB'],['X',44,60,85,1],['T',45,50,3,14,'нейтрализация']");
s=s.replace("36:[80,68,0.1,'soap'],41:[35,68,0.1,'acid'],45:[35,70,0.1,'rinse','cold']",
            "36:[80,68,0.1,'soap'],41:[60,68,0.1,'acid'],45:[35,70,0.1,'rinse','cold']");
if(s===before){console.log('FAIL: шаблон пр.9 не найден');process.exit(1);}
fs.writeFileSync(f,s);
console.log('OK   пр.9: вторая нейтрализация 50 °C, заправка 60 °C — тепловой удар устранён');
NODEEOF

node tools/check.mjs
node build.mjs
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
const base='http://localhost:8080';
let bad=0;
const css=await(await fetch(base+'/assets/app.css')).text();
for(const t of ['--font-display','.hintbox','.chart','.tone','.steps-t','#agent .panel','.totop','.legend']){
 const ok=css.includes(t);if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+'CSS '+t);
}
for(const p of ['/','/programs','/program9','/machines','/recipes','/lab','/calc','/articles','/glossary','/studio']){
 const r=await fetch(base+p);const t=await r.text();
 const ok=r.status===200&&!/ style="/.test(t);
 if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+p+' '+r.status);
}
const qs=['Чем T858 отличается от 737 XL?','сколько соли для тёмного тона','краситель 2 % на 200 кг сколько кг','почему пятна после щёлочи','как красить бирюзу','что проверяет валидатор','программа 9','модуль ванны 1600 л 200 кг'];
for(const q of qs){
 const r=await fetch(base+'/api/agent',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({q,history:[]})});
 const j=await r.json();
 const ok=r.status===200&&j.answer&&j.answer.length>60;
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'бот «'+q.slice(0,30)+'» → '+(j.source||'?')+', '+(j.answer||'').length+' симв., ссылок '+((j.links||[]).length));
}
const ctx=await(await fetch(base+'/api/agent',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({q:'а для тёмного?',history:[{role:'user',content:'сколько соли для светлого тона'},{role:'assistant',content:'Соль 10-20 г/л'}]})})).json();
const okc=ctx.answer&&ctx.answer.includes('60');
if(!okc)bad++;
console.log((okc?'OK   ':'FAIL ')+'бот держит контекст диалога');
console.log(bad?'\nОШИБОК: '+bad:'\nВСЁ РАБОТАЕТ: дизайн, страницы, ассистент');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== АУДИТ ЗАКРЫТ: верификатор декодирует HTML, валидатор уточнён, пр.9 чистая ==="
echo "Запуск: node dev-server.mjs   →   http://localhost:8080/programs"
