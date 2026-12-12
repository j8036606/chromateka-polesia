import {norm,CHEM} from './pdata.js';
import {validate,autofix} from './validate.js';
import {gantt,compare,timeline,GANTT_LEGEND} from './labcharts.js';
import {profileSVG,barsSVG,phases,resources} from './charts.js';
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const VKEY='chroma.versions.v1';
export const TYPES={S:'Старт',E:'Конец',C:'Вызов оператора',X:'Перекачка ПБ→машина',T:'Регулятор температур',D:'Дозирование',R:'Слив',start:'Старт программы',end:'Конец программы',call:'Вызов оператора',transfer:'Перекачка ПБ→машина',temp:'Регулятор температур',dose:'Дозирование',drain:'Слив'};
const DEF={S:()=>['S',0],E:()=>['E',0],C:()=>['C',0,'acid','PB'],X:()=>['X',0,60,85,1],
 T:()=>['T',0,60,2,14,'промывка'],D:()=>['D',0,'BdD1',15,60,0,'fresh','water2'],R:()=>['R',0,'full',2,'stop']};
export function renumber(p){
 const map={};p.steps.forEach((t,i)=>{map[t[1]]=i+1;t[1]=i+1;});
 ['pb','bdd'].forEach(k=>{if(!p[k])return;const o={};Object.keys(p[k]).forEach(old=>{const n=map[old];if(n)o[n]=p[k][old];});p[k]=o;});
 return p;}
export function op(p,action,a,b){
 const i=Number(a);
 if(action==='up'&&i>0){const t=p.steps[i];p.steps[i]=p.steps[i-1];p.steps[i-1]=t;}
 else if(action==='down'&&i<p.steps.length-1){const t=p.steps[i];p.steps[i]=p.steps[i+1];p.steps[i+1]=t;}
 else if(action==='del'){p.steps.splice(i,1);}
 else if(action==='dup'){p.steps.splice(i+1,0,JSON.parse(JSON.stringify(p.steps[i])));}
 else if(action==='add'){p.steps.splice(i+1,0,DEF[b]?DEF[b]():DEF.T());}
 return renumber(p);}
export function applyStep(p,i,d){
 const t=p.steps[i],k=t[0];const n=t[1];
 if(k==='C')p.steps[i]=['C',n,d.chem,d.target];
 else if(k==='X')p.steps[i]=['X',n,+d.temp,+d.level,+d.min];
 else if(k==='T')p.steps[i]=['T',n,+d.temp,+d.grad,d.hold===''?null:+d.hold,d.label];
 else if(k==='D')p.steps[i]=['D',n,d.tank,+d.min,+d.temp,+d.grad,d.medium,d.rinse];
 else if(k==='R')p.steps[i]=['R',n,d.mode,+d.min,d.pump];
 return p;}
function fld(id,label,type,val,step){return '<label for="'+id+'">'+esc(label)+'<input id="'+id+'" data-f="'+id+'" type="'+type+'"'+(step?' step="'+step+'"':'')+' value="'+esc(val)+'"></label>';}
function sel(id,label,opts,val){return '<label for="'+id+'">'+esc(label)+'<select id="'+id+'" data-f="'+id+'">'+opts.map(o=>{const v=Array.isArray(o)?o[0]:o,t=Array.isArray(o)?o[1]:o;
 return '<option value="'+esc(v)+'"'+(String(val)===String(v)?' selected':'')+'>'+esc(t)+'</option>';}).join('')+'</select></label>';}
export function stepForm(p,i){
 const t=p.steps[i];if(!t)return '<p class="muted">Шаг не найден</p>';
 const k=t[0];let f='';
 if(k==='C')f=sel('chem','Химикат',Object.entries(CHEM).map(([v,n])=>[v,n]),t[2])+sel('target','Куда',['PB','BdD1'],t[3]);
 else if(k==='X')f=fld('temp','Температура, °C','number',t[2])+fld('level','Уровень, см','number',t[3])+fld('min','Время, мин','number',t[4],'0.1');
 else if(k==='T')f=fld('temp','Температура, °C','number',t[2])+fld('grad','Градиент, °C/мин','number',t[3],'0.5')+fld('hold','Выдержка, мин (пусто = не задана)','number',t[4]===null?'':t[4],'1')+fld('label','Назначение','text',t[5]);
 else if(k==='D')f=sel('tank','Бак',['BdD1','BdD2'],t[2])+fld('min','Время, мин','number',t[3],'1')+fld('temp','Температура, °C','number',t[4])+fld('grad','Градиент (0 = линейно)','number',t[5],'0.5')+sel('medium','Среда',[['fresh','свежая вода'],['bath','красильная ванна']],t[6])+sel('rinse','Промывка',['water2','water1','—'],t[7]);
 else if(k==='R')f=sel('mode','Режим',[['full','ПОЛНЫЙ'],['level','уровень']],t[2])+fld('min','Время, мин','number',t[3],'0.1')+sel('pump','Насос',[['stop','СТОП'],['run','работает']],t[4]);
 else f='<p class="muted">Системный шаг — параметры не редактируются.</p>';
 return '<div class="dhead"><h2>Шаг '+String(t[1]).padStart(3,'0')+' · '+esc(TYPES[k])+'</h2><button class="icon" data-act="drawer:close" aria-label="Закрыть">✕</button></div>'
 +'<form id="stepform" data-i="'+i+'"><div class="grid2">'+f+'</div>'
 +'<p class="cta"><button class="btn" type="submit">Применить</button><button class="btn ghost" type="button" data-act="drawer:close">Отмена</button></p></form>';}
export function versions(id){try{const v=JSON.parse(localStorage.getItem(VKEY));return (v&&v[id])||[]}catch{return[]}}
export function saveVersion(id,p,name){
 let all={};try{all=JSON.parse(localStorage.getItem(VKEY))||{}}catch{}
 const arr=all[id]||[];arr.unshift({ts:new Date().toLocaleString('ru-RU'),name:name||'версия',json:JSON.stringify(p)});
 all[id]=arr.slice(0,10);try{localStorage.setItem(VKEY,JSON.stringify(all))}catch{}}
export function delVersion(id,i){let all={};try{all=JSON.parse(localStorage.getItem(VKEY))||{}}catch{}
 if(all[id]){all[id].splice(i,1);try{localStorage.setItem(VKEY,JSON.stringify(all))}catch{}}}
export function renderEditor(ctx){
 const p=ctx.prog(),F=ctx.findings(),S=norm(p),V=versions(p.id);
 const bad=new Set(F.filter(x=>x.sev==='error').map(x=>x.n)),wr=new Set(F.filter(x=>x.sev==='warn').map(x=>x.n));
 return '<h1>Редактор программ</h1>'+ctx.selector()
 +'<div class="row tight"><button class="btn" data-act="ed:add:-1:T">+ Шаг в конец</button>'
 +'<button class="btn ghost" data-act="ed:fixall">Исправить всё автоматически</button>'
 +'<button class="btn ghost" data-act="ed:ver">Сохранить версию</button>'
 +'<button class="btn ghost" data-act="ed:exp">Экспорт JSON</button>'
 +'<button class="btn ghost" data-act="ed:reset">Вернуть исходную</button></div>'
 +'<div class="kpis"><div class="kpi"><b>'+S.length+'</b><span>шагов</span></div>'
 +'<div class="kpi '+(bad.size?'err':'ok')+'"><b>'+bad.size+'</b><span>ошибок</span></div>'
 +'<div class="kpi warn"><b>'+wr.size+'</b><span>предупреждений</span></div>'
 +'<div class="kpi"><b>'+Math.round(timeline(p).total)+'</b><span>мин расчётно</span></div>'
 +'<div class="kpi"><b>'+V.length+'</b><span>версий</span></div></div>'
 +(F.length?'<h2>Замечания · исправление по одному</h2>'+F.map((x,i)=>'<div class="finding '+esc(x.sev)+'"><span class="step">шаг '+x.n+'</span><span class="code">'+esc(x.code)+'</span> <b>'+(x.sev==='error'?'Ошибка':'Предупреждение')+'</b><br>'+esc(x.msg)
   +(x.fix?'<div class="mtool"><button class="btn sm" data-act="ed:fix:'+i+'">Исправить</button></div>':'<div class="muted">Ручная правка: откройте шаг и измените параметры.</div>')+'</div>').join('')
  :'<div class="hintbox">✓ Замечаний нет — программа соответствует всем правилам валидатора.</div>')
 +'<h2>Шаги программы</h2><div class="tablewrap"><table class="wide grid-t ed-t"><caption>'+esc(p.name)+' · нажмите ✎ для правки, ⧉ для копии</caption><thead><tr><th scope="col">№</th><th scope="col">Функция</th><th scope="col">Параметры</th><th scope="col">Действия</th></tr></thead><tbody>'
 +S.map((s,i)=>{let d='';
  if(s.fn==='start'||s.fn==='end')d='системная';
  else if(s.fn==='call')d=(CHEM[s.chem]||s.chem)+' → '+s.target;
  else if(s.fn==='transfer')d=s.temp+' °C · '+s.level+' см · '+s.min+' мин';
  else if(s.fn==='temp')d=s.temp+' °C · градиент '+s.grad+' · выдержка '+(s.hold===null?'—':s.hold)+' мин · '+s.label;
  else if(s.fn==='dose')d=s.tank+' · '+(s.grad>0?'градиент '+s.grad:'линейно '+s.min+' мин')+' · '+s.temp+' °C · '+(s.medium==='fresh'?'свежая вода':'красильная ванна');
  else d=(s.mode==='full'?'ПОЛНЫЙ':'уровень')+' · '+s.min+' мин · насос '+s.pump;
  return '<tr class="'+(bad.has(s.n)?'bad':wr.has(s.n)?'warnc':'')+'"><td>'+String(s.n).padStart(3,'0')+'</td><td>'+esc(TYPES[s.fn]||s.fn)+'</td><td>'+esc(d)+'</td>'
   +'<td class="ed-acts"><button class="icon" data-act="ed:edit:'+i+'" aria-label="Изменить шаг">✎</button>'
   +'<button class="icon" data-act="ed:up:'+i+'" aria-label="Выше">↑</button>'
   +'<button class="icon" data-act="ed:down:'+i+'" aria-label="Ниже">↓</button>'
   +'<button class="icon" data-act="ed:dup:'+i+'" aria-label="Дублировать">⧉</button>'
   +'<button class="icon" data-act="ed:add:'+i+':T" aria-label="Вставить шаг ниже">＋</button>'
   +'<button class="icon" data-act="ed:del:'+i+'" aria-label="Удалить шаг">✕</button></td></tr>';}).join('')
 +'</tbody></table></div>'
 +'<h2>Версии программы</h2>'+(V.length?'<div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Сохранено</th><th scope="col">Имя</th><th scope="col"></th></tr></thead><tbody>'
  +V.map((v,i)=>'<tr><td>'+esc(v.ts)+'</td><td>'+esc(v.name)+'</td><td class="ed-acts"><button class="btn sm ghost" data-act="ed:restore:'+i+'">Восстановить</button><button class="icon" data-act="ed:verdel:'+i+'" aria-label="Удалить версию">✕</button></td></tr>').join('')
  +'</tbody></table></div>':'<p class="muted">Версий пока нет — сохраните текущее состояние перед правками.</p>')
 +'<h2>Импорт JSON</h2><label class="sr-only" for="edimp">JSON программы</label><textarea id="edimp" placeholder="Вставьте JSON программы"></textarea><p class="cta"><button class="btn ghost" data-act="ed:imp">Импортировать</button></p>';}
export function renderGraphs(ctx){
 const p=ctx.prog(),other=ctx.store[ctx.cmpIdx]||ctx.store[0];
 return '<h1>Графики программ</h1>'+ctx.selector()
 +'<h2>Температурный профиль</h2>'+profileSVG(p)
 +'<h2>Диаграмма Ганта · '+esc(p.name)+'</h2>'+gantt(p)
 +'<div class="legend">'+GANTT_LEGEND.map(l=>'<span><i data-bg="'+l[2]+'"></i>'+esc(l[1])+'</span>').join('')+'</div>'
 +'<h2>Время по фазам</h2>'+barsSVG(phases(p))
 +'<h2>Сравнение с другой программой</h2><div class="row tight"><label for="cmpsel">Сравнить с</label><select id="cmpsel" data-act="ed:cmp">'
 +ctx.store.map((x,i)=>'<option value="'+i+'"'+(i===ctx.cmpIdx?' selected':'')+'>'+esc(x.name)+'</option>').join('')+'</select></div>'
 +compare(p,other)
 +'<h2>Ресурсы</h2><div class="kpis">'+Object.entries(resources(p)).map(([k,v])=>'<div class="kpi"><b>'+esc(v)+'</b><span>'+esc(k)+'</span></div>').join('')+'</div>';}
const DOSE={light:{dye:0.5,salt:15,soda:8,caustic:0,acid:1,soap:2},medium:{dye:2,salt:40,soda:12,caustic:1.5,acid:1,soap:2},dark:{dye:4,salt:70,soda:18,caustic:2.5,acid:1.2,soap:2.5},black:{dye:8,salt:90,soda:22,caustic:3.5,acid:1.5,soap:3}};
export const CALC_DOSE=DOSE;
export function renderCalc(ctx){
 const c=ctx.calc;
 return '<h1>Инженерный калькулятор</h1><p class="lead">Навески, модуль ванны, время выхода на режим, ресурсы и себестоимость — всё считается мгновенно при вводе.</p>'
 +'<form id="cxform" class="panelbox cx"><div class="grid2">'
 +'<label for="cx-tone">Тон<select id="cx-tone" data-c="tone"><option value="light"'+(c.tone==='light'?' selected':'')+'>Светлый ≤1 %</option><option value="medium"'+(c.tone==='medium'?' selected':'')+'>Средний 1–3 %</option><option value="dark"'+(c.tone==='dark'?' selected':'')+'>Тёмный 3–6 %</option><option value="black"'+(c.tone==='black'?' selected':'')+'>Чёрный >6 %</option></select></label>'
 +'<label for="cx-load">Загрузка, кг<input id="cx-load" data-c="load" type="number" min="1" value="'+c.load+'"></label>'
 +'<label for="cx-vol">Объём ванны, л<input id="cx-vol" data-c="vol" type="number" min="1" value="'+c.vol+'"></label>'
 +'<label for="cx-dye">Краситель, % owf<input id="cx-dye" data-c="dye" type="number" step="0.1" min="0" value="'+c.dye+'"></label>'
 +'<label for="cx-salt">Соль, г/л<input id="cx-salt" data-c="salt" type="number" step="1" min="0" value="'+c.salt+'"></label>'
 +'<label for="cx-soda">Сода, г/л<input id="cx-soda" data-c="soda" type="number" step="0.5" min="0" value="'+c.soda+'"></label>'
 +'<label for="cx-caustic">Каустик 100 %, г/л<input id="cx-caustic" data-c="caustic" type="number" step="0.1" min="0" value="'+c.caustic+'"></label>'
 +'<label for="cx-soap">Моющее, г/л<input id="cx-soap" data-c="soap" type="number" step="0.1" min="0" value="'+c.soap+'"></label>'
 +'<label for="cx-t1">Нагрев от, °C<input id="cx-t1" data-c="t1" type="number" value="'+c.t1+'"></label>'
 +'<label for="cx-t2">Нагрев до, °C<input id="cx-t2" data-c="t2" type="number" value="'+c.t2+'"></label>'
 +'<label for="cx-g">Градиент, °C/мин<input id="cx-g" data-c="g" type="number" step="0.5" min="0.5" value="'+c.g+'"></label>'
 +'<label for="cx-price">Цена красителя, BYN/кг<input id="cx-price" data-c="price" type="number" step="1" min="0" value="'+c.price+'"></label>'
 +'</div><p class="cta"><button class="btn ghost" type="button" data-act="cx:preset">Подставить нормы тона</button><button class="btn ghost" type="button" data-act="cx:csv">Выгрузить CSV</button></p></form>'
 +'<div id="cxout"></div>';}
export function calcOut(c){
 const kg=x=>+(x*c.vol/1000).toFixed(2),dyeKg=+(c.dye/100*c.load).toFixed(3);
 const lr=c.load>0?(c.vol/c.load):0,dT=Math.abs(c.t2-c.t1),ramp=c.g>0?dT/c.g:0;
 const water=+(c.load*8/1000*6).toFixed(2),steam=Math.round(c.load*1.35);
 const cost=Math.round(dyeKg*c.price+c.load*5.4);
 const rows=[['Модуль ванны','1 : '+lr.toFixed(1)],['Краситель, кг',dyeKg],['Соль NaCl, кг',kg(c.salt)],
  ['Сода кальцинированная, кг',kg(c.soda)],['Каустик 100 %, кг',kg(c.caustic)],['Каустик 50 % раствор, кг',+(kg(c.caustic)*2).toFixed(2)],
  ['Моющее, кг (на цикл)',kg(c.soap)],['Глауберова соль вместо NaCl, кг',+(kg(c.salt)*2).toFixed(2)],
  ['Перепад температур, °C',dT],['Время выхода на режим, мин',+ramp.toFixed(1)],
  ['Вода на партию, м³ (оценка)',water],['Пар на партию, кг (оценка)',steam],['Себестоимость, BYN (оценка)',cost]];
 const grad=[1,1.5,2,2.5,3,4].map(x=>'<tr><td>'+x+' °C/мин</td><td>'+(dT/x).toFixed(1)+' мин</td><td>'+(x>3?'выше нормы':'в норме')+'</td></tr>').join('');
 return '<h2>Результат</h2><div class="tablewrap"><table class="grid-t"><tbody>'
 +rows.map(r=>'<tr><th scope="row">'+esc(r[0])+'</th><td><b>'+esc(r[1])+'</b></td></tr>').join('')
 +'</tbody></table></div><h2>Подбор градиента</h2><div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Градиент</th><th scope="col">Время</th><th scope="col">Оценка</th></tr></thead><tbody>'+grad+'</tbody></table></div>'
 +'<div class="hintbox">Дозирование при изотерме ведётся по времени, градиент 0. Каустик 50 % — навеска ×2. Оценки воды и пара ориентировочные: сверяйте со счётчиками.</div>';}
export function calcCsv(c){
 const kg=x=>+(x*c.vol/1000).toFixed(2);
 return '\ufeffПараметр;Значение\nЗагрузка, кг;'+c.load+'\nОбъём, л;'+c.vol+'\nКраситель, кг;'+(c.dye/100*c.load).toFixed(3)
 +'\nСоль, кг;'+kg(c.salt)+'\nСода, кг;'+kg(c.soda)+'\nКаустик 100 %, кг;'+kg(c.caustic)+'\nМоющее, кг;'+kg(c.soap)
 +'\nМодуль ванны;1:'+(c.vol/c.load).toFixed(1)+'\nВремя нагрева, мин;'+(Math.abs(c.t2-c.t1)/c.g).toFixed(1);}
