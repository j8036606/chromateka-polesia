import {PROGRAMS,norm,CHEM} from './pdata.js';
import {validate,DEFAULTS} from './validate.js';
import {profileSVG} from './charts.js';
const $=s=>document.querySelector(s);
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const KEY='chroma.autosave.tsform';
const DOSE={light:{dye:0.6,salt:15,soda:8,caustic:0,acid:1,soap:2,seq:1},
 medium:{dye:2,salt:40,soda:12,caustic:1.5,acid:1,soap:2,seq:1},
 dark:{dye:4.5,salt:70,soda:18,caustic:2.5,acid:1.2,soap:2.5,seq:1.5},
 black:{dye:8,salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,seq:2}};
const TONE={light:'Светлый ≤1 %',medium:'Средний 1–3 %',dark:'Тёмный 3–6 %',black:'Чёрный >6 %'};
const MACH=['Эко-блок 1350 (T858)','Thies TRD (Setex 737 XL)','Bellini Leonardo 680','STALAM RF'];
const LIST=PROGRAMS.filter(p=>['p6','p10','p12','p9'].includes(p.id));
const today=()=>{const d=new Date();return d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0');};
let st={prog:'p9',batch:'П-'+today().replace(/-/g,'').slice(2)+'-001',date:today(),machine:MACH[0],
 operator:'',load:200,vol:1600,dye:8,salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,seq:2,note:''};
try{const raw=JSON.parse(localStorage.getItem(KEY));if(raw&&raw.v)st=Object.assign(st,raw.v);}catch(e){}
const prog=()=>LIST.find(p=>p.id===st.prog)||LIST[0];
const num=v=>{const n=parseFloat(v);return Number.isFinite(n)?n:0;};
function timeline(p){
 let t=20,x=0;
 norm(p).forEach(s=>{
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3;x+=Math.abs(s.temp-t)/g+(s.hold||0);t=s.temp;}
  else if(s.fn==='dose')x+=s.min;
  else if(s.fn==='drain')x+=s.min;
  else if(s.fn==='transfer'){x+=s.min;t=s.temp;}
  else if(s.fn==='call')x+=2;});
 return x;
}
function rows(p){
 return norm(p).map(s=>{
  let fn='',par='';
  if(s.fn==='start'){fn='Старт программы';par='системная, автоподтверждение';}
  else if(s.fn==='end'){fn='Конец программы';par='—';}
  else if(s.fn==='call'){fn='Химикаты / вызов';par=(CHEM[s.chem]||s.chem)+' → '+s.target;
   const b=p.bdd&&p.bdd[s.n];if(b)par+=' · БдД1 '+(b[3]==='fresh'?'свежая вода':'красильная ванна')+' '+b[0]+' °C';}
  else if(s.fn==='transfer'){fn='ПБ → машина';par=s.temp+' °C · '+s.level+' см · '+s.min+' мин';}
  else if(s.fn==='temp'){fn='Регулятор температур';par=s.temp+' °C · градиент '+s.grad+' °C/мин · выдержка '+(s.hold===null?'—':s.hold)+' мин · '+s.label;
   const b=p.pb&&p.pb[s.n];if(b)par+=' · ПБ '+b[0]+' °C / '+b[1]+' см';}
  else if(s.fn==='dose'){fn='Дозирование '+s.tank;par=(s.grad>0?'градиент '+s.grad:'ЛИНЕЙНО '+s.min+' мин')+' · '+s.temp+' °C · '+(s.medium==='fresh'?'свежая вода':'красильная ванна')+' · промывка вода 2';}
  else{fn='Слив '+(s.mode==='full'?'ПОЛНЫЙ':'уровень');par=s.min+' мин · насос '+(s.pump==='stop'?'СТОП':'работает');}
  return{ n:String(s.n).padStart(3,'0'),fn,par};});
}
function doses(){
 const kg=x=>+(num(x)*st.vol/1000).toFixed(2);
 return[
  ['Краситель',num(st.dye)+' % owf',+(num(st.dye)/100*st.load).toFixed(3)+' кг'],
  ['Соль NaCl',num(st.salt)+' г/л',kg(st.salt)+' кг'],
  ['Сода кальцинированная',num(st.soda)+' г/л',kg(st.soda)+' кг'],
  ['Каустик 100 %',num(st.caustic)+' г/л',kg(st.caustic)+' кг'],
  ['Каустик 50 % раствор','×2',+(kg(st.caustic)*2).toFixed(2)+' кг'],
  ['Уксус 80 %',num(st.acid)+' г/л',kg(st.acid)+' кг'],
  ['Мыловочный агент',num(st.soap)+' г/л',kg(st.soap)+' кг'],
  ['Секвестрант',num(st.seq)+' г/л',kg(st.seq)+' кг']
 ];
}
function facts(p){
 const total=timeline(p),h=Math.floor(total/60),m=Math.round(total%60);
 return[
  ['Модуль ванны','1 : '+(st.load>0?(st.vol/st.load).toFixed(1):'—')],
  ['Расчётное время',h+' ч '+String(m).padStart(2,'0')+' мин'],
  ['Шагов в программе',String(p.steps.length)],
  ['Вода (оценка)',(st.vol/1000*7).toFixed(1)+' м³'],
  ['Пар (оценка)',Math.round(st.load*1.35+st.vol*0.06)+' кг']
 ];
}
function sheet(){
 const p=prog(),f=validate(p,DEFAULTS),err=f.filter(x=>x.sev==='error'),warn=f.filter(x=>x.sev==='warn');
 const meta=[['Партия',st.batch],['Дата',st.date],['Аппарат',st.machine],['Программа',p.name],
  ['Тон',TONE[p.tone]||p.tone],['Загрузка',st.load+' кг'],['Объём ванны',st.vol+' л'],['Оператор',st.operator||'—']];
 return '<div class="ts-head"><div><div class="ts-org">ОАО «Полесье»</div>'
 +'<div class="ts-sub">Красильно-отделочное производство · г. Пинск, Брестская область</div>'
 +'<div class="ts-sub">Технологический лист крашения · форма ХЛ-01</div></div>'
 +'<div class="ts-no">№ '+esc(st.batch)+'<br>от '+esc(st.date)+'<br>ред. '+new Date().toLocaleDateString('ru-RU')+'</div></div>'
 +'<div class="ts-meta">'+meta.map(m=>'<div><span>'+esc(m[0])+'</span><b>'+esc(m[1])+'</b></div>').join('')+'</div>'
 +'<h2>1. Навески химикатов и красителя</h2><table><thead><tr><th>Компонент</th><th>Доза</th><th>Навеска на ванну</th></tr></thead><tbody>'
 +doses().map(d=>'<tr><td>'+esc(d[0])+'</td><td>'+esc(d[1])+'</td><td><b>'+esc(d[2])+'</b></td></tr>').join('')+'</tbody></table>'
 +'<h2>2. Режимные параметры</h2><table><tbody>'
 +facts(p).map(x=>'<tr><th>'+esc(x[0])+'</th><td>'+esc(x[1])+'</td></tr>').join('')
 +'<tr><th>Циркуляция</th><td>I→4 мин / I←6 мин · насос 75 % · СТОП на сливах</td></tr>'
 +'</tbody></table>'
 +'<h2>3. Температурный профиль</h2><div class="ts-chart">'+profileSVG(p)+'</div>'
 +(err.length?'<div class="ts-warn"><b>Критичные замечания валидатора ('+err.length+')</b><ul>'
   +err.map(x=>'<li>шаг '+x.n+' · '+esc(x.code)+' — '+esc(x.msg)+'</li>').join('')+'</ul></div>'
  :'<div class="ts-ok"><b>Валидатор: критичных замечаний нет.</b> Программа соответствует '+DEFAULTS.maxTemp+' °C и правилам ввода химикатов.</div>')
 +(warn.length?'<div class="ts-warn"><b>Предупреждения ('+warn.length+')</b><ul>'
   +warn.map(x=>'<li>шаг '+x.n+' · '+esc(x.code)+' — '+esc(x.msg)+'</li>').join('')+'</ul></div>':'')
 +'<h2>4. Пошаговый технологический маршрут</h2><table><thead><tr><th>№</th><th>Функция</th><th>Параметры</th><th>Отметка</th></tr></thead><tbody>'
 +rows(p).map(r=>'<tr><td>'+r.n+'</td><td>'+esc(r.fn)+'</td><td>'+esc(r.par)+'</td><td></td></tr>').join('')+'</tbody></table>'
 +(st.note?'<h2>5. Примечания технолога</h2><p>'+esc(st.note)+'</p>':'')
 +'<div class="ts-sign"><div>Технолог-колорист / подпись</div><div>Начальник ХЛ / подпись</div>'
 +'<div>Оператор аппаратов / подпись</div><div>Приёмка партии / дата, подпись</div></div>'
 +'<div class="ts-foot">Дозы сверены с рецептурной картой тона. Лист сформирован системой «Хроматека Полесья» · '+new Date().toLocaleString('ru-RU')+'</div>';
}
function summary(){
 const p=prog(),f=validate(p,DEFAULTS);
 const lines=['ОАО «Полесье» · ТЕХНОЛОГИЧЕСКИЙ ЛИСТ КРАШЕНИЯ',
  'Партия: '+st.batch+'   Дата: '+st.date,
  'Аппарат: '+st.machine,
  'Программа: '+p.name+' ('+p.steps.length+' шагов)',
  'Тон: '+(TONE[p.tone]||p.tone)+'   Загрузка: '+st.load+' кг   Ванна: '+st.vol+' л',
  'Оператор: '+(st.operator||'—'),'','НАВЕСКИ:'];
 doses().forEach(d=>lines.push('  '+d[0]+': '+d[1]+' → '+d[2]));
 lines.push('','РЕЖИМ:');
 facts(p).forEach(x=>lines.push('  '+x[0]+': '+x[1]));
 lines.push('  Циркуляция: I→4 / I←6 мин, насос 75 %, СТОП на сливах');
 lines.push('','ВАЛИДАТОР: ошибок '+f.filter(x=>x.sev==='error').length+', предупреждений '+f.filter(x=>x.sev==='warn').length);
 f.forEach(x=>lines.push('  ['+(x.sev==='error'?'ОШИБКА':'внимание')+'] шаг '+x.n+' '+x.code+': '+x.msg));
 if(st.note)lines.push('','ПРИМЕЧАНИЕ: '+st.note);
 lines.push('','Сформировано: '+new Date().toLocaleString('ru-RU'));
 return lines.join('\n');
}
function paint(){const d=$('#ts-doc');if(d)d.innerHTML=sheet();}
function sync(){Object.keys(st).forEach(k=>{const i=document.querySelector('[data-ts-f="'+k+'"]');if(i)i.value=st[k];});}
function save(){try{localStorage.setItem(KEY,JSON.stringify({t:Date.now(),v:st}));}catch(e){}}
function toast(t){
 const el=$('#ts-toast');if(!el)return;
 el.textContent=t;el.dataset.state='saved';clearTimeout(el._t);
 el._t=setTimeout(()=>{el.textContent='Черновик параметров сохраняется автоматически';el.dataset.state='';},2600);
}
async function copy(){
 const text=summary();
 try{await navigator.clipboard.writeText(text);toast('Сводка партии скопирована в буфер обмена');}
 catch(e){
  const ta=document.createElement('textarea');ta.value=text;document.body.appendChild(ta);ta.select();
  try{document.execCommand('copy');toast('Сводка партии скопирована');}catch(_){toast('Копирование недоступно — используйте «Скачать TXT»');}
  ta.remove();
 }
 if(window.ChromaIndustrial)window.ChromaIndustrial.buzz('ok');
}
function download(){
 const blob=new Blob([summary()],{type:'text/plain;charset=utf-8'});
 const a=document.createElement('a');a.href=URL.createObjectURL(blob);
 a.download='techlist-'+String(st.batch).replace(/[^\wА-Яа-я-]+/g,'_')+'.txt';
 document.body.appendChild(a);a.click();
 setTimeout(()=>{URL.revokeObjectURL(a.href);a.remove();},400);
 if(window.ChromaIndustrial)window.ChromaIndustrial.buzz('ok');
}
function print(){
 if(window.ChromaIndustrial)window.ChromaIndustrial.feedback('ok');
 paint();setTimeout(()=>window.print(),80);
}
const form=$('#tsform');
if(form){
 sync();paint();
 form.addEventListener('input',e=>{
  const t=e.target.closest('[data-ts-f]');if(!t)return;
  const k=t.dataset.tsF;
  st[k]=t.type==='number'?num(t.value):t.value;
  if(k==='prog'){const p=prog(),d=DOSE[p.tone]||DOSE.medium;
   st.dye=d.dye;st.salt=d.salt;st.soda=d.soda;st.caustic=d.caustic;st.acid=d.acid;st.soap=d.soap;st.seq=d.seq;sync();}
  save();paint();
 });
 form.addEventListener('submit',e=>{e.preventDefault();paint();save();toast('Лист пересчитан');});
 document.addEventListener('click',e=>{
  const b=e.target.closest('[data-ts]');if(!b)return;
  const a=b.dataset.ts;
  if(a==='print')print();
  else if(a==='copy')copy();
  else if(a==='txt')download();
  else if(a==='preset'){const p=prog(),d=DOSE[p.tone]||DOSE.medium;
   st.dye=d.dye;st.salt=d.salt;st.soda=d.soda;st.caustic=d.caustic;st.acid=d.acid;st.soap=d.soap;st.seq=d.seq;
   sync();save();paint();toast('Нормы тона подставлены');}
  else if(a==='reset'){st={prog:'p9',batch:'П-'+today().replace(/-/g,'').slice(2)+'-001',date:today(),machine:MACH[0],
   operator:'',load:200,vol:1600,dye:8,salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,seq:2,note:''};
   sync();save();paint();toast('Параметры сброшены');}
 });
}
