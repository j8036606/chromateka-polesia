set -e
cd ~/chromateka-polesia

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/editor.js';
let s=fs.readFileSync(f,'utf8');
const old="export const TYPES={S:'Старт',E:'Конец',C:'Вызов оператора',X:'Перекачка ПБ→машина',T:'Регулятор температур',D:'Дозирование',R:'Слив'};";
const neu="export const TYPES={S:'Старт',E:'Конец',C:'Вызов оператора',X:'Перекачка ПБ→машина',T:'Регулятор температур',D:'Дозирование',R:'Слив',start:'Старт программы',end:'Конец программы',call:'Вызов оператора',transfer:'Перекачка ПБ→машина',temp:'Регулятор температур',dose:'Дозирование',drain:'Слив'};";
if(s.includes(old)){s=s.replace(old,neu);fs.writeFileSync(f,s);console.log('OK   editor.js: русские названия функций в таблице шагов');}
else console.log('• editor.js: TYPES уже расширен');
NODEEOF

cat > public/assets/studio.js <<'EOF'
import {PROGRAMS,norm,CHEM} from './pdata.js';
import {validate,autofix,DEFAULTS,RULES} from './validate.js';
import {profileSVG} from './charts.js';
import {DB,save,snap,undo,canUndo,reseed,randomize,MACHINES,TONES,STATUS,DSTATUS,CATS,metrics} from './opsdata.js';
import {gauge} from './opscharts.js';
import * as OPS from './ops.js';
import * as LAB from './labdata.js';
import * as ED from './editor.js';
const $=s=>document.querySelector(s),$$=s=>[...document.querySelectorAll(s)];
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const LS={get:(k,d)=>{try{const v=JSON.parse(localStorage.getItem(k));return v??d}catch{return d}},set:(k,v)=>{try{localStorage.setItem(k,JSON.stringify(v))}catch{}}};
let cfg=Object.assign({},DEFAULTS,LS.get('cfg',{}));
['maxTemp','maxGrad','minMigration','soapMin','soapMax'].forEach(k=>{cfg[k]=Number(cfg[k])||DEFAULTS[k];});
let store=LS.get('progs',null);
if(!Array.isArray(store)||!store.length||!store[0]||!Array.isArray(store[0].steps))store=JSON.parse(JSON.stringify(PROGRAMS));
let cur=0,csrf='',dragId=null,lastFocus=null,tabSig='',queued=false,searchTimer=0;
let catKind='dyes',catSort='name',noteTag='',cmpIdx=1;
const calc=Object.assign({tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},LS.get('calc',{}));
const ui=Object.assign({q:'',machine:'',status:'',period:'90',sort:'date-desc',density:1,scale:100,target:85,problem:false,motion:true,accent:'#0e9aa7',tab:'dash'},LS.get('ui',{}));
ui.density=Math.min(2,Math.max(0,Number(ui.density)||0));
ui.scale=Math.min(125,Math.max(90,Number(ui.scale)||100));
ui.target=Math.min(100,Math.max(70,Number(ui.target)||85));
if(!/^#[0-9a-f]{6}$/i.test(ui.accent))ui.accent='#0e9aa7';
const sel=new Set();
const P=()=>store[cur]||store[0];
const F=()=>{try{return validate(P(),cfg)}catch(e){console.error(e);return[]}};
const TABS=[['dash','Обзор'],['batches','Журнал партий'],['defects','Брак / перекрасы'],['stock','Склад'],['kpi','KPI RFT'],['cat','Каталоги'],['notes','Заметки'],['edit','Редактор'],['prog','Программы'],['valid','Валидатор'],['grad','Калькулятор'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал проверок'],['set','Настройки']];
if(!TABS.some(t=>t[0]===ui.tab))ui.tab='dash';
const DATATABS=['batches','defects','stock'];
const SORTS={batches:[['date-desc','Дата ↓'],['date-asc','Дата ↑'],['load-desc','Загрузка ↓'],['dE-desc','ΔE ↓'],['id-asc','№ ↑'],['manual','Ручной порядок']],defects:[['date-desc','Дата ↓'],['loss-desc','Потери ↓'],['id-asc','№ ↑']],stock:[['value-desc','Сумма ↓'],['qty-asc','Остаток ↑'],['exp-asc','Срок ↑'],['id-asc','Код ↑']]};
function applyStyles(root){const r=root||document;
 r.querySelectorAll('[data-w]').forEach(el=>{el.style.width=el.dataset.w+'%';});
 r.querySelectorAll('[data-l]').forEach(el=>{el.style.left=el.dataset.l+'%';});
 r.querySelectorAll('[data-bg]').forEach(el=>{el.style.background=el.dataset.bg;});}
function announce(t){const l=$('#live');if(l)l.textContent=t;}
function toast(msg,undoable){const t=$('#toast');if(!t)return;t.innerHTML='<span>'+esc(msg)+'</span>'+(undoable?'<button data-act="undo">Отменить</button>':'');t.classList.add('on');clearTimeout(t._h);t._h=setTimeout(()=>t.classList.remove('on'),undoable?8000:2600);}
function openDrawer(html){lastFocus=document.activeElement;const d=$('#drawer');d.innerHTML=html;applyStyles(d);d.classList.add('on');$('#scrim').classList.add('on');
 ['header','main','footer'].forEach(t=>{const el=document.querySelector(t);if(el)el.setAttribute('inert','');});
 const f=d.querySelector('input,select,textarea,button');if(f)f.focus();}
function closeDrawer(){const d=$('#drawer');if(!d.classList.contains('on'))return;d.classList.remove('on');$('#scrim').classList.remove('on');
 ['header','main','footer'].forEach(t=>{const el=document.querySelector(t);if(el)el.removeAttribute('inert');});
 if(lastFocus&&lastFocus.isConnected)lastFocus.focus();}
function ctlBuild(){
 const m=$('#ctl [data-ctl=machine]');m.innerHTML='<option value="">Все аппараты</option>'+MACHINES.map(x=>'<option value="'+esc(x.id)+'">'+esc(x.name)+'</option>').join('');
 const s=$('#ctl [data-ctl=status]');
 const opts=ui.tab==='batches'?Object.entries(STATUS):ui.tab==='defects'?Object.entries(DSTATUS):ui.tab==='stock'?CATS.map(c=>[c,c]):[];
 s.innerHTML='<option value="">Все</option>'+opts.map(([k,v])=>'<option value="'+esc(k)+'">'+esc(v)+'</option>').join('');s.disabled=!opts.length;
 const so=$('#ctl [data-ctl=sort]'),list=SORTS[ui.tab]||SORTS.batches;
 so.innerHTML=list.map(([k,v])=>'<option value="'+k+'">'+v+'</option>').join('');so.disabled=!SORTS[ui.tab];
 if(!list.some(x=>x[0]===ui.sort))ui.sort=list[0][0];
 tabSig=ui.tab;}
function ctlSync(){
 if(tabSig!==ui.tab)ctlBuild();
 $('#ctl [data-ctl=machine]').value=ui.machine;
 $('#ctl [data-ctl=status]').value=ui.status;
 $('#ctl [data-ctl=sort]').value=ui.sort;
 $('#ctl [data-ctl=period]').value=ui.period;
 $('#ctl [data-ctl=density]').value=ui.density;$('#ctl [data-v=density]').textContent=['плотно','средне','свободно'][ui.density];
 $('#ctl [data-ctl=scale]').value=ui.scale;$('#ctl [data-v=scale]').textContent=ui.scale+'%';
 $('#ctl [data-ctl=target]').value=ui.target;$('#ctl [data-v=target]').textContent=ui.target+'%';
 $('#ctl [data-ctl=accent]').value=ui.accent;
 $('#ctl [data-ctl=problem]').checked=ui.problem;$('#ctl [data-ctl=motion]').checked=ui.motion;
 if(document.activeElement!==$('#ctl [data-ctl=q]'))$('#ctl [data-ctl=q]').value=ui.q;
 const root=document.documentElement;
 root.style.setProperty('--rowpad',[4,8,13][ui.density]+'px');
 root.style.setProperty('--ui-scale',ui.scale+'%');
 root.style.setProperty('--turq',ui.accent);
 document.body.classList.toggle('no-motion',!ui.motion);}
function tabs(){$('#tabs').innerHTML=TABS.map(([k,t])=>'<button role="tab" id="tab-'+k+'" data-t="'+k+'" aria-controls="p-'+k+'" aria-selected="'+(k===ui.tab)+'" tabindex="'+(k===ui.tab?'0':'-1')+'"'+(k===ui.tab?' class="on"':'')+'>'+t+'</button>').join('');
 $$('.spanel').forEach(s=>{s.classList.toggle('on',s.dataset.p===ui.tab);s.setAttribute('aria-labelledby','tab-'+s.dataset.p);});}
function pruneSel(){if(!DATATABS.includes(ui.tab)){sel.clear();return;}
 const ids=new Set(DB[ui.tab].map(r=>r.id));[...sel].forEach(id=>{if(!ids.has(id))sel.delete(id);});}
function selProg(){return '<div class="row tight"><label for="psel">Программа</label><select id="psel" data-act="progsel">'+store.map((p,i)=>'<option value="'+i+'"'+(i===cur?' selected':'')+'>'+esc(p.name)+'</option>').join('')+'</select><button class="btn ghost" data-act="reval">Проверить</button></div>';}
function logRun(){const f=F(),j=LS.get('journal',[]);j.unshift({t:new Date().toLocaleString('ru-RU'),p:P().name,e:f.filter(x=>x.sev==='error').length,w:f.filter(x=>x.sev==='warn').length});LS.set('journal',j.slice(0,60));}
function findingsHTML(){const f=F();return f.length?f.map(x=>'<div class="finding '+esc(x.sev)+'"><span class="step">шаг '+x.n+'</span><span class="code">'+esc(x.code)+'</span> <b>'+(x.sev==='error'?'Ошибка':'Предупреждение')+'</b><br>'+esc(x.msg)+(x.fix?' <em>· автоисправимо</em>':'')+'</div>').join(''):'<div class="hintbox">✓ Замечаний нет — программа соответствует правилам.</div>';}
function stepTable(){const f=F(),bad=new Set(f.filter(x=>x.sev==='error').map(x=>x.n)),wr=new Set(f.filter(x=>x.sev==='warn').map(x=>x.n));
 return '<div class="tablewrap"><table class="wide grid-t"><caption>'+esc(P().name)+' · '+norm(P()).length+' шагов</caption><thead><tr><th scope="col">№</th><th scope="col">Тип</th><th scope="col">Параметры</th></tr></thead><tbody>'+norm(P()).map(s=>{let d='';
  if(s.fn==='start'||s.fn==='end')d='системная';
  else if(s.fn==='call')d='вызов: '+(CHEM[s.chem]||s.chem)+' → '+s.target;
  else if(s.fn==='transfer')d=s.temp+' °C, '+s.level+' см, '+s.min+' мин';
  else if(s.fn==='temp')d=s.temp+' °C, градиент '+s.grad+', выдержка '+(s.hold===null?'—':s.hold)+' мин · '+s.label;
  else if(s.fn==='dose')d=s.tank+', '+(s.grad>0?'градиент '+s.grad:'ЛИНЕЙНО '+s.min+' мин')+', '+s.temp+' °C, '+(s.medium==='fresh'?'свежая вода':'КРАСИЛЬНАЯ ВАННА');
  else d=(s.mode==='full'?'ПОЛНЫЙ':'частичный')+', '+s.min+' мин, насос '+s.pump;
  const pb=P().pb&&P().pb[s.n]?'<br><small class="muted">ПБ: '+P().pb[s.n][0]+' °C / '+P().pb[s.n][1]+' см</small>':'';
  return '<tr class="'+(bad.has(s.n)?'bad':wr.has(s.n)?'warnc':'')+'"><td>'+String(s.n).padStart(3,'0')+'</td><td>'+esc(ED.TYPES[s.fn]||s.fn)+'</td><td>'+esc(d)+pb+'</td></tr>';}).join('')+'</tbody></table></div>';}
function dashHTML(){
 const bs=OPS.filterRows('batches',ui),ids=new Set(bs.map(b=>b.id));
 const m=metrics(bs,ui.target,DB.defects.filter(d=>ids.has(d.batch))),f=F();
 const low=DB.stock.filter(x=>x.qty<x.min).length,open=DB.defects.filter(d=>d.status!=='closed').length;
 return '<h1>Обзор лаборатории</h1><div class="kpis"><div class="kpi ok"><b>'+m.rftPct+'%</b><span>right-first-time</span></div><div class="kpi"><b>'+m.total+'</b><span>партий за период</span></div><div class="kpi warn"><b>'+open+'</b><span>открытых дефектов</span></div><div class="kpi err"><b>'+low+'</b><span>позиций ниже мин.</span></div><div class="kpi"><b>'+m.dE+'</b><span>средний ΔE</span></div><div class="kpi '+(f.filter(x=>x.sev==='error').length?'err':'ok')+'"><b>'+f.filter(x=>x.sev==='error').length+'</b><span>ошибок в программе</span></div></div>'
 +'<div class="split kpi-top"><div>'+gauge(m.rftPct,m.target,ui.accent)+'</div><div><h2>Текущая программа</h2>'+selProg()+'<p class="muted">'+esc(P().name)+' · '+norm(P()).length+' шагов</p>'+profileSVG(P())+'</div></div>'
 +'<div class="hintbox">Каталоги, заметки и редактор программ — новые вкладки сверху. Отмена действия — Ctrl+Z.</div>';}
function progHTML(){return '<h1>Программы T858</h1>'+selProg()+'<div class="row tight"><button class="btn" data-act="fix">Автоисправление</button><button class="btn ghost" data-act="exp">Экспорт JSON</button><button class="btn ghost" data-act="saveprog">Сохранить</button><button class="btn ghost" data-act="gotoedit">Открыть в редакторе</button></div>'+findingsHTML()+'<h2>Шаги</h2>'+stepTable();}
function validHTML(){return '<h1>Валидатор</h1>'+selProg()+findingsHTML()+'<h2>Свод правил</h2><div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Код</th><th scope="col">Правило</th></tr></thead><tbody>'+RULES.map(r=>'<tr><td>'+esc(r[0])+'</td><td>'+esc(r[1])+'</td></tr>').join('')+'</tbody></table></div>';}
function logHTML(){const j=LS.get('journal',[]);return '<h1>Журнал проверок</h1><div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Время</th><th scope="col">Программа</th><th scope="col">Ошибки</th><th scope="col">Предупр.</th></tr></thead><tbody>'+(j.map(x=>'<tr><td>'+esc(x.t)+'</td><td>'+esc(x.p)+'</td><td>'+esc(x.e)+'</td><td>'+esc(x.w)+'</td></tr>').join('')||'<tr><td colspan="4" class="empty">Пусто</td></tr>')+'</tbody></table></div><p class="cta"><button class="btn ghost" data-act="clrlog">Очистить</button></p>';}
function setHTML(){return '<h1>Настройки валидатора</h1><div class="grid2"><label for="s1">Макс. температура, °C<input id="s1" type="number" value="'+cfg.maxTemp+'"></label><label for="s2">Макс. градиент<input id="s2" type="number" step="0.5" value="'+cfg.maxGrad+'"></label><label for="s3">Мин. миграция, мин<input id="s3" type="number" value="'+cfg.minMigration+'"></label><label for="s4">Мыловка от, °C<input id="s4" type="number" value="'+cfg.soapMin+'"></label></div><p class="cta"><button class="btn" data-act="ssave">Сохранить</button> <button class="btn ghost" data-act="sreset">Сбросить программы</button> <button class="btn danger" data-act="reseed">Пересоздать демо-данные</button></p>';}
async function recPanel(el){
 el.innerHTML='<h1>Рецептуры</h1><div id="rlist" class="muted">Загрузка…</div><form id="rf" class="panelbox"><label for="rn">Название<input id="rn"></label><label for="rt">Тон<input id="rt"></label><label for="rfx">Фиксация<input id="rfx"></label><p class="cta"><button class="btn">Добавить</button></p></form>';
 try{const j=await(await fetch('/api/recipes')).json();const list=$('#rlist');if(!list)return;
  list.innerHTML='<div class="tablewrap"><table class="wide grid-t"><thead><tr><th scope="col">ID</th><th scope="col">Название</th><th scope="col">Тон</th><th scope="col">Фиксация</th><th scope="col"></th></tr></thead><tbody>'+((j.items||[]).map(x=>'<tr><td>'+esc(x.id)+'</td><td>'+esc(x.name)+'</td><td>'+esc(x.tone)+'</td><td>'+esc(x.fix)+'</td><td><button class="btn sm danger" data-act="recdel:'+esc(x.id)+'" aria-label="Удалить">×</button></td></tr>').join('')||'<tr><td colspan="5" class="empty">Пусто</td></tr>')+'</tbody></table></div>';
 }catch{const l=$('#rlist');if(l)l.textContent='Реестр недоступен';}
 const rf=$('#rf');if(rf)rf.onsubmit=async e=>{e.preventDefault();await fetch('/api/recipes',{method:'POST',headers:{'Content-Type':'application/json','X-CSRF':csrf},body:JSON.stringify({name:$('#rn').value,tone:$('#rt').value,fix:$('#rfx').value})});toast('Рецептура добавлена');recPanel(el);};}
function render(){
 ctlSync();tabs();pruneSel();
 const el=$('.spanel.on');if(!el)return;
 const w=el.querySelector('.tablewrap'),sy=w?w.scrollTop:0,sx=w?w.scrollLeft:0;
 el.setAttribute('aria-busy','true');
 const ctx={ui,sel,cfg,store,catKind,catSort,noteTag,cmpIdx,calc,prog:P,findings:F,selector:selProg};
 try{
  if(DATATABS.includes(ui.tab))ctx.rows=OPS.filterRows(ui.tab,ui);
  if(ui.tab==='batches')el.innerHTML=OPS.renderBatches(ctx);
  else if(ui.tab==='defects')el.innerHTML=OPS.renderDefects(ctx);
  else if(ui.tab==='stock')el.innerHTML=OPS.renderStock(ctx);
  else if(ui.tab==='kpi'){ctx.rows=OPS.filterRows('batches',ui);el.innerHTML=OPS.renderKPI(ctx);}
  else if(ui.tab==='cat')el.innerHTML=LAB.renderCatalogs(ctx);
  else if(ui.tab==='notes')el.innerHTML=LAB.renderNotes(ctx);
  else if(ui.tab==='edit')el.innerHTML=ED.renderEditor(ctx);
  else if(ui.tab==='grad'){el.innerHTML=ED.renderCalc(ctx);const o=el.querySelector('#cxout');if(o)o.innerHTML=ED.calcOut(calc);}
  else if(ui.tab==='charts')el.innerHTML=ED.renderGraphs(ctx);
  else if(ui.tab==='dash')el.innerHTML=dashHTML();
  else if(ui.tab==='prog')el.innerHTML=progHTML();
  else if(ui.tab==='valid')el.innerHTML=validHTML();
  else if(ui.tab==='log')el.innerHTML=logHTML();
  else if(ui.tab==='set')el.innerHTML=setHTML();
  else if(ui.tab==='rec')recPanel(el);
  applyStyles(el);
 }catch(err){
  console.error(err);
  el.innerHTML='<div class="finding error"><b>Не удалось отрисовать вкладку «'+esc(ui.tab)+'»</b><br>'+esc(err&&err.message?err.message:String(err))+'<br><small class="muted">'+esc(String(err&&err.stack||'').split('\n').slice(0,3).join(' · '))+'</small><div class="mtool"><button class="btn sm" data-act="retry">Повторить</button> <button class="btn sm ghost" data-act="sreset">Сбросить программы</button></div></div>';
 }
 const w2=el.querySelector('.tablewrap');if(w2){w2.scrollTop=sy;w2.scrollLeft=sx;}
 el.setAttribute('aria-busy','false');
 if(ctx.rows)announce('Найдено записей: '+ctx.rows.length);}
function schedule(){if(queued)return;queued=true;requestAnimationFrame(()=>{queued=false;render();});}
function download(name,text,type){const b=new Blob([text],{type:type||'text/plain;charset=utf-8'});const a=document.createElement('a');a.href=URL.createObjectURL(b);a.download=name;document.body.appendChild(a);a.click();setTimeout(()=>{URL.revokeObjectURL(a.href);a.remove();},300);}
function bulk(act){const col=ui.tab,ids=[...sel];if(!ids.length)return;
 if(act==='clear'){sel.clear();schedule();return;}
 snap('массовое действие');
 if(act==='del')DB[col]=DB[col].filter(r=>!ids.includes(r.id));
 else if(col==='stock'&&act==='order'){const names=DB.stock.filter(r=>ids.includes(r.id)).map(r=>r.name+' — '+Math.max(0,r.max-r.qty)+' '+r.unit);download('zayavka.txt','Заявка на пополнение\n'+names.join('\n'));toast('Заявка сформирована');sel.clear();save();schedule();return;}
 else DB[col].forEach(r=>{if(ids.includes(r.id)){r.status=act;if(col==='batches'&&act==='ok')r.reworks=0;}});
 save();sel.clear();schedule();toast('Изменено записей: '+ids.length,true);}
document.addEventListener('click',async e=>{
 if(e.target.id==='scrim'){closeDrawer();return;}
 const t=e.target.closest('[data-act]');if(!t)return;
 if(t.tagName==='SELECT'||(t.tagName==='INPUT'&&t.type!=='checkbox'))return;
 const a=t.dataset.act,p=a.split(':');
 if(p[0]==='drawer'){closeDrawer();return;}
 if(p[0]==='retry'){schedule();return;}
 if(p[0]==='cat'){
  if(p[1]==='kind'){catKind=p[2];schedule();return;}
  if(p[1]==='new'){openDrawer(LAB.itemForm(p[2],null));return;}
  if(p[1]==='open'){openDrawer(LAB.itemForm(p[2],p[3]));return;}
  if(p[1]==='del'){LAB.delItem(p[2],p[3]);closeDrawer();schedule();toast('Запись удалена',true);return;}
  if(p[1]==='export'){download(p[2]+'.csv',LAB.csvLab(p[2]),'text/csv;charset=utf-8');toast('CSV выгружен');return;}
  return;}
 if(p[0]==='note'){
  if(p[1]==='new'){openDrawer(LAB.noteForm(null));return;}
  if(p[1]==='open'){openDrawer(LAB.noteForm(p[2]));return;}
  if(p[1]==='del'){LAB.delNote(p[2]);closeDrawer();schedule();toast('Заметка удалена',true);return;}
  if(p[1]==='pin'){LAB.pinNote(p[2]);schedule();return;}
  if(p[1]==='tag'){noteTag=p.slice(2).join(':');schedule();return;}
  if(p[1]==='export'){download('notes.json',JSON.stringify(LAB.LAB.notes,null,2),'application/json');toast('Заметки выгружены');return;}
  return;}
 if(p[0]==='ed'){
  const p0=P();
  if(p[1]==='edit'){openDrawer(ED.stepForm(p0,+p[2]));return;}
  if(['up','down','del','dup'].includes(p[1])){ED.op(p0,p[1],+p[2]);LS.set('progs',store);schedule();toast('Шаг изменён',true);return;}
  if(p[1]==='add'){ED.op(p0,'add',+p[2],p[3]||'T');LS.set('progs',store);schedule();toast('Шаг добавлен',true);return;}
  if(p[1]==='fix'){const f=F()[+p[2]];if(f&&f.fix){f.fix(p0);ED.renumber(p0);LS.set('progs',store);schedule();toast('Исправлено: '+f.code,true);}return;}
  if(p[1]==='fixall'){const n=autofix(p0,F(),cfg);ED.renumber(p0);LS.set('progs',store);schedule();toast('Автоисправлений: '+n,true);return;}
  if(p[1]==='ver'){ED.saveVersion(p0.id,p0,'ручное сохранение');schedule();toast('Версия сохранена');return;}
  if(p[1]==='restore'){const v=ED.versions(p0.id)[+p[2]];if(v){store[cur]=JSON.parse(v.json);LS.set('progs',store);schedule();toast('Версия восстановлена',true);}return;}
  if(p[1]==='verdel'){ED.delVersion(p0.id,+p[2]);schedule();return;}
  if(p[1]==='exp'){download(p0.id+'.json',JSON.stringify(p0,null,2),'application/json');return;}
  if(p[1]==='reset'){const o=PROGRAMS.find(x=>x.id===p0.id);if(o){store[cur]=JSON.parse(JSON.stringify(o));LS.set('progs',store);schedule();toast('Возвращена исходная версия',true);}return;}
  if(p[1]==='imp'){try{const o=JSON.parse($('#edimp').value);if(!o||!Array.isArray(o.steps))throw 0;store[cur]=o;LS.set('progs',store);schedule();toast('Программа импортирована');}catch{toast('Некорректный JSON');}return;}
  return;}
 if(p[0]==='cx'){
  if(p[1]==='preset'){Object.assign(calc,ED.CALC_DOSE[calc.tone]);LS.set('calc',calc);schedule();toast('Нормы тона подставлены');return;}
  if(p[1]==='csv'){download('raschet.csv',ED.calcCsv(calc),'text/csv;charset=utf-8');toast('Расчёт выгружен');return;}
  return;}
 if(p[0]==='undo'){const l=LAB.undoLab()||undo();toast(l?'Отменено: '+l:'Нечего отменять');schedule();return;}
 if(p[0]==='logout'){await fetch('/api/logout',{method:'POST'});toast('Вы вышли');gate();return;}
 if(p[0]==='reset'){Object.assign(ui,{q:'',machine:'',status:'',period:'90',sort:(SORTS[ui.tab]||SORTS.batches)[0][0],problem:false});sel.clear();LS.set('ui',ui);schedule();toast('Фильтры сброшены');return;}
 if(p[0]==='randomize'){snap('демо-данные');randomize();schedule();toast('Сгенерирован новый демо-набор',true);return;}
 if(p[0]==='reseed'){snap('пересоздание');reseed();schedule();toast('Данные пересозданы',true);return;}
 if(p[0]==='print'){window.print();return;}
 if(p[0]==='sel'){sel.has(p[2])?sel.delete(p[2]):sel.add(p[2]);schedule();return;}
 if(p[0]==='selall'){const rows=OPS.filterRows(ui.tab,ui);const all=rows.length&&rows.every(r=>sel.has(r.id));rows.forEach(r=>all?sel.delete(r.id):sel.add(r.id));schedule();return;}
 if(p[0]==='bulk'){bulk(p[2]);return;}
 if(p[0]==='new'){sel.clear();openDrawer(OPS.drawerHTML(p[1],null));return;}
 if(p[0]==='open'){openDrawer(OPS.drawerHTML(p[1],p[2]));return;}
 if(p[0]==='newdef'){closeDrawer();openDrawer(OPS.drawerHTML('defects',null));const s=$('#drawer [data-f=batch]');if(s)s.value=p[1];return;}
 if(p[0]==='del'){snap('удаление');DB[p[1]]=DB[p[1]].filter(r=>r.id!==p[2]);sel.delete(p[2]);save();closeDrawer();schedule();toast('Запись удалена',true);return;}
 if(p[0]==='move'){openDrawer(OPS.moveHTML(p[1],p[2]));return;}
 if(p[0]==='consume'){openDrawer(OPS.consumeHTML());return;}
 if(p[0]==='export'){
  if(p[1]==='kpi'){const rows=OPS.filterRows('batches',ui),ids=new Set(rows.map(b=>b.id));download('kpi-rft.json',JSON.stringify(metrics(rows,ui.target,DB.defects.filter(d=>ids.has(d.batch))),null,2),'application/json');toast('Отчёт KPI выгружен');return;}
  download(p[1]+'.csv',OPS.csv(p[1],OPS.filterRows(p[1],ui)),'text/csv;charset=utf-8');toast('CSV выгружен');return;}
 if(p[0]==='view'){const tab=p[1],i=+p[2];
  if(a.startsWith('view:save')){const inp=$('.spanel.on .vname');const name=(inp&&inp.value.trim())||('Вид '+((DB.views[tab]||[]).length+1));
   DB.views[tab]=DB.views[tab]||[];DB.views[tab].push({name,q:ui.q,machine:ui.machine,status:ui.status,period:ui.period,sort:ui.sort,problem:ui.problem});save();schedule();toast('Вид «'+name+'» сохранён');return;}
  if(a.startsWith('view:apply')){const v=DB.views[tab][i];if(!v)return;Object.assign(ui,{q:v.q,machine:v.machine,status:v.status,period:v.period,sort:v.sort,problem:v.problem});LS.set('ui',ui);schedule();toast('Вид применён');return;}
  if(a.startsWith('view:del')){snap('удаление вида');DB.views[tab].splice(i,1);save();schedule();toast('Вид удалён',true);return;}
  return;}
 if(p[0]==='recdel'){await fetch('/api/recipes?id='+encodeURIComponent(p[1]),{method:'DELETE',headers:{'X-CSRF':csrf}});toast('Рецептура удалена');schedule();return;}
 if(a==='gotoedit'){ui.tab='edit';LS.set('ui',ui);schedule();return;}
 if(a==='fix'){const n=autofix(P(),F(),cfg);LS.set('progs',store);logRun();schedule();toast('Применено исправлений: '+n,true);return;}
 if(a==='saveprog'){LS.set('progs',store);toast('Программы сохранены');return;}
 if(a==='exp'){download(P().id+'.json',JSON.stringify(P(),null,2),'application/json');return;}
 if(a==='reval'){logRun();schedule();toast('Проверка выполнена');return;}
 if(a==='clrlog'){LS.set('journal',[]);schedule();return;}
 if(a==='ssave'){cfg.maxTemp=+$('#s1').value||140;cfg.maxGrad=+$('#s2').value||3;cfg.minMigration=+$('#s3').value||10;cfg.soapMin=+$('#s4').value||95;LS.set('cfg',cfg);schedule();toast('Настройки сохранены');return;}
 if(a==='sreset'){store=JSON.parse(JSON.stringify(PROGRAMS));cur=0;LS.set('progs',store);schedule();toast('Программы сброшены');return;}
});
document.addEventListener('change',e=>{
 const s=e.target.closest('[data-act]');
 if(s&&s.dataset.act==='progsel'){cur=+s.value;schedule();return;}
 if(s&&s.dataset.act==='cat:sort'){catSort=s.value;schedule();return;}
 if(s&&s.dataset.act==='ed:cmp'){cmpIdx=+s.value;schedule();return;}
 if(s&&s.dataset.act.startsWith('status:')){const[,col,id]=s.dataset.act.split(':');const r=DB[col].find(x=>x.id===id);
  if(r){snap('смена статуса');r.status=s.value;save();schedule();toast('Статус обновлён',true);}return;}
 if(s&&s.dataset.c){const k=s.dataset.c;calc[k]=k==='tone'?s.value:(parseFloat(s.value)||0);LS.set('calc',calc);const o=$('#cxout');if(o){o.innerHTML=ED.calcOut(calc);applyStyles(o);}return;}
 const c=e.target.closest('[data-ctl]');
 if(c&&c.type!=='search'&&c.type!=='range'&&c.type!=='color'){const k=c.dataset.ctl;ui[k]=c.type==='checkbox'?c.checked:c.value;
  if(k==='machine'||k==='status'||k==='period')sel.clear();LS.set('ui',ui);schedule();}
});
document.addEventListener('input',e=>{
 const cx=e.target.closest('[data-c]');
 if(cx&&cx.tagName!=='SELECT'){const k=cx.dataset.c;calc[k]=parseFloat(cx.value)||0;LS.set('calc',calc);const o=$('#cxout');if(o){o.innerHTML=ED.calcOut(calc);applyStyles(o);}return;}
 const c=e.target.closest('[data-ctl]');if(!c)return;const k=c.dataset.ctl;
 if(c.type==='search'){ui.q=c.value;LS.set('ui',ui);clearTimeout(searchTimer);searchTimer=setTimeout(schedule,140);return;}
 if(c.type==='range'||c.type==='color'){ui[k]=c.type==='range'?+c.value:c.value;LS.set('ui',ui);if(k==='accent'){ctlSync();schedule();}else ctlSync();}
});
document.addEventListener('submit',e=>{
 const f=e.target;
 if(f.id==='catform'){e.preventDefault();const d={};f.querySelectorAll('[data-f]').forEach(i=>d[i.dataset.f]=i.type==='number'?(parseFloat(i.value)||0):i.value);LAB.saveItem(f.dataset.kind,f.dataset.id,d);closeDrawer();schedule();toast('Каталог сохранён',true);return;}
 if(f.id==='noteform'){e.preventDefault();const g=k=>f.querySelector('[data-f='+k+']');
  LAB.saveNote(f.dataset.id,{title:g('title').value.trim()||'Без названия',body:g('body').value,tags:g('tags').value.split(',').map(x=>x.trim()).filter(Boolean).slice(0,8),pinned:g('pinned').checked});
  closeDrawer();schedule();toast('Заметка сохранена',true);return;}
 if(f.id==='stepform'){e.preventDefault();const d={};f.querySelectorAll('[data-f]').forEach(i=>d[i.dataset.f]=i.value);ED.applyStep(P(),+f.dataset.i,d);LS.set('progs',store);closeDrawer();schedule();toast('Шаг обновлён',true);return;}
 if(f.id==='dform'){e.preventDefault();const d={};f.querySelectorAll('[data-f]').forEach(i=>d[i.dataset.f]=i.value);OPS.saveForm(f.dataset.col,f.dataset.id,d);closeDrawer();schedule();toast('Сохранено',true);return;}
 if(f.id==='mform'){e.preventDefault();const d={};f.querySelectorAll('[data-f]').forEach(i=>d[i.dataset.f]=i.value);OPS.applyMove(f.dataset.id,f.dataset.type,d);closeDrawer();schedule();toast('Движение проведено',true);return;}
 if(f.id==='cform'){e.preventDefault();const g=k=>f.querySelector('[data-f='+k+']');const rows=OPS.consumeCalc(g('prog').value,+g('vol').value,+g('load').value,g('dye').value);
  const miss=rows.filter(r=>!r.ok),out=$('#cout');
  if(out){out.innerHTML=OPS.consumeTable(rows)+(miss.length?'<div class="hintbox">Не хватает: '+miss.map(r=>esc(r.name)).join(', ')+' — списание только по доступным позициям.</div>':'');applyStyles(out);}
  OPS.applyConsume(rows.filter(r=>r.ok),'Программа '+g('prog').value,'Лаборатория');schedule();toast('Списание проведено',true);return;}
 if(f.id==='cxform'){e.preventDefault();return;}
});
document.addEventListener('dragstart',e=>{const r=e.target.closest('[data-drag]');if(!r)return;dragId=r.dataset.drag;r.classList.add('dragging');e.dataTransfer.effectAllowed='move';try{e.dataTransfer.setData('text/plain',dragId)}catch{}});
document.addEventListener('dragend',()=>{$$('.dragging').forEach(x=>x.classList.remove('dragging'));$$('.dragover').forEach(x=>x.classList.remove('dragover'));$$('.kcol.over').forEach(x=>x.classList.remove('over'));dragId=null;});
document.addEventListener('dragover',e=>{const col=e.target.closest('[data-drop]');if(col){e.preventDefault();col.classList.add('over');return;}
 const row=e.target.closest('[data-row]');if(row&&dragId&&ui.tab==='batches'){e.preventDefault();row.classList.add('dragover');}});
document.addEventListener('dragleave',e=>{const row=e.target.closest('[data-row]');if(row)row.classList.remove('dragover');const col=e.target.closest('[data-drop]');if(col)col.classList.remove('over');});
document.addEventListener('drop',e=>{
 const col=e.target.closest('[data-drop]');
 if(col&&dragId){e.preventDefault();const r=DB.defects.find(x=>x.id===dragId);
  if(r&&r.status!==col.dataset.drop){snap('перенос карточки');r.status=col.dataset.drop;save();schedule();toast('Перенесено: '+col.dataset.drop,true);}else schedule();return;}
 const row=e.target.closest('[data-row]');
 if(row&&dragId&&ui.tab==='batches'){e.preventDefault();const to=row.dataset.row;
  if(to!==dragId){const a=DB.batches.findIndex(x=>x.id===dragId),b=DB.batches.findIndex(x=>x.id===to);
   if(a>=0&&b>=0){snap('порядок строк');const[m]=DB.batches.splice(a,1);DB.batches.splice(b,0,m);ui.sort='manual';LS.set('ui',ui);save();schedule();toast('Порядок изменён',true);}}
  else schedule();}
});
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'){closeDrawer();return;}
 if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='z'&&!/^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement.tagName)){
  const l=LAB.undoLab()||undo();if(l){e.preventDefault();toast('Отменено: '+l);schedule();}return;}
 if(e.key!=='Tab')return;const d=$('#drawer');if(!d.classList.contains('on'))return;
 const f=[...d.querySelectorAll('a[href],button:not([disabled]),input,select,textarea,[tabindex]:not([tabindex="-1"])')].filter(x=>x.offsetParent!==null);
 if(!f.length)return;const first=f[0],last=f[f.length-1];
 if(e.shiftKey&&document.activeElement===first){e.preventDefault();last.focus();}
 else if(!e.shiftKey&&document.activeElement===last){e.preventDefault();first.focus();}
});
$('#tabs').addEventListener('click',e=>{const b=e.target.closest('button[data-t]');if(!b)return;ui.tab=b.dataset.t;sel.clear();LS.set('ui',ui);schedule();});
$('#tabs').addEventListener('keydown',e=>{
 if(!['ArrowLeft','ArrowRight','Home','End'].includes(e.key))return;
 const btns=[...$('#tabs').querySelectorAll('button')],i=btns.indexOf(document.activeElement);if(i<0)return;
 e.preventDefault();let j=i;
 if(e.key==='ArrowLeft')j=(i-1+btns.length)%btns.length;
 if(e.key==='ArrowRight')j=(i+1)%btns.length;
 if(e.key==='Home')j=0;if(e.key==='End')j=btns.length-1;
 btns[j].focus();ui.tab=btns[j].dataset.t;sel.clear();LS.set('ui',ui);schedule();});
async function gate(){try{const j=await(await fetch('/api/me')).json();csrf=j.csrf||'';$('#gate').hidden=!!j.auth;$('#app').hidden=!j.auth;if(j.auth)schedule();}catch{$('#err').textContent='Сервер недоступен';}}
$('#lf').onsubmit=async e=>{e.preventDefault();$('#err').textContent='';
 try{const r=await fetch('/api/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:$('#u').value,pass:$('#p').value})});
  if(r.ok){$('#p').value='';gate();return;}
  let m='Неверный логин или пароль';try{const j=await r.json();if(j&&j.error)m=j.error;}catch{}
  $('#err').textContent=m;}catch{$('#err').textContent='Ошибка сети';}};
gate();
EOF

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
const base='http://localhost:8080';let bad=0;
const html=await(await fetch(base+'/studio')).text();
for(const id of ['p-cat','p-notes','p-edit','p-grad','p-charts','p-dash','p-prog','p-valid','p-log','p-set','p-rec']){
 const ok=html.includes('id="'+id+'"');if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+'панель '+id);}
const js=await(await fetch(base+'/assets/studio.js')).text();
for(const k of ["ui.tab==='edit'","ED.renderEditor","LAB.renderCatalogs","LAB.renderNotes","ED.renderCalc","ED.renderGraphs","catch(err)"]){
 const ok=js.includes(k);if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+'studio.js: '+k);}
const PD=await import('./public/assets/pdata.js');
const ED=await import('./public/assets/editor.js');
const VA=await import('./public/assets/validate.js');
const LB=await import('./public/assets/labdata.js');
const ctx={ui:{q:''},sel:new Set(),cfg:VA.DEFAULTS,store:PD.PROGRAMS,catKind:'dyes',catSort:'name',noteTag:'',cmpIdx:1,
 calc:{tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},
 prog:()=>PD.PROGRAMS[4],findings:()=>VA.validate(PD.PROGRAMS[4],VA.DEFAULTS),selector:()=>'<select></select>'};
const tests=[['Редактор',()=>ED.renderEditor(ctx)],['Графики',()=>ED.renderGraphs(ctx)],['Калькулятор',()=>ED.renderCalc(ctx)+ED.calcOut(ctx.calc)],['Каталоги',()=>LB.renderCatalogs(ctx)],['Заметки',()=>LB.renderNotes(ctx)]];
for(const [name,fn] of tests){
 try{const out=fn();const ok=typeof out==='string'&&out.length>400;if(!ok)bad++;
  console.log((ok?'OK   ':'FAIL ')+'рендер «'+name+'»: '+out.length+' симв.');}
 catch(e){bad++;console.log('FAIL рендер «'+name+'»: '+e.message);}
}
const p=JSON.parse(JSON.stringify(PD.PROGRAMS[4]));
const n0=p.steps.length;ED.op(p,'dup',3);ED.op(p,'del',5);ED.op(p,'add',2,'T');
const okn=p.steps.length===n0&&p.steps.every((t,i)=>t[1]===i+1);
if(!okn)bad++;console.log((okn?'OK   ':'FAIL ')+'редактор: вставка/копия/удаление + сквозная перенумерация');
console.log(bad?'\nОШИБОК: '+bad:'\nРЕДАКТОР И ВСЕ ВКЛАДКИ РЕНДЕРЯТСЯ');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ИСПРАВЛЕНО: вкладка «Редактор» рендерится, ошибки видны в панели ==="
echo "Запуск: node dev-server.mjs → http://localhost:8080/studio → вкладка «Редактор»"
echo "Если вкладка снова пустая — в панели появится текст ошибки: пришлите его."
