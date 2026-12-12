import {DB,save,snap,uid,MACHINES,OPERATORS,TONES,STATUS,DSTATUS,SEV,DTYPES,CAUSES,CATS,UNITS,metrics,pareto,DOSES,NEEDMAP,COST,calcBatch,iso,today,days} from './opsdata.js';
import {gauge,trend,paretoSVG,hist,hbars,donut,HUES} from './opscharts.js';
const esc=s=>String(s??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const hay=r=>[r.id,r.shade,r.operator,r.machine,r.name,r.cat,r.type,r.cause,r.tone,r.status,r.lot,r.supplier,r.loc].filter(Boolean).join(' ').toLowerCase();
const opt=(o,v)=>Object.entries(o).map(([k,t])=>'<option value="'+esc(k)+'"'+(String(k)===String(v)?' selected':'')+'>'+esc(t)+'</option>').join('');
const list=(a,v)=>a.map(x=>'<option value="'+esc(x)+'"'+(x===v?' selected':'')+'>'+esc(x)+'</option>').join('');
const money=n=>Math.round(n).toLocaleString('ru-RU')+' BYN';
export function filterRows(tab,ui){
 let rows=tab==='batches'?DB.batches.slice():tab==='defects'?DB.defects.slice():DB.stock.slice();
 const cut={'7':7,'30':30,'90':90,'all':99999}[ui.period]||99999;
 if(tab!=='stock')rows=rows.filter(r=>days(r.date)>=-cut);
 if(ui.q){const q=ui.q.toLowerCase();rows=rows.filter(r=>hay(r).includes(q));}
 if(ui.machine&&(tab==='batches'))rows=rows.filter(r=>r.machine===ui.machine);
 if(ui.machine&&tab==='defects'){const ids=new Set(DB.batches.filter(b=>b.machine===ui.machine).map(b=>b.id));rows=rows.filter(r=>ids.has(r.batch));}
 if(ui.status){if(tab==='batches')rows=rows.filter(r=>r.status===ui.status);if(tab==='defects')rows=rows.filter(r=>r.status===ui.status);if(tab==='stock')rows=rows.filter(r=>r.cat===ui.status);}
 if(ui.problem){if(tab==='batches')rows=rows.filter(r=>r.status!=='ok');if(tab==='defects')rows=rows.filter(r=>r.status!=='closed');if(tab==='stock')rows=rows.filter(r=>r.qty<r.min||days(r.expiry)<45);}
 if(ui.sort!=='manual'){const[a,dir]=ui.sort.split('-'),s=dir==='asc'?1:-1;
  const gv=r=>a==='date'?r.date:a==='load'?r.load:a==='dE'?r.dE:a==='qty'?r.qty:a==='value'?r.qty*r.price:a==='loss'?r.lossCost:a==='exp'?r.expiry:r.id;
  rows.sort((x,y)=>{const A=gv(x),B=gv(y);return (A>B?1:A<B?-1:0)*s;});}
 return rows;}
function chips(tab){const v=DB.views[tab]||[];
 return '<div class="views" role="group" aria-label="Сохранённые виды"><span class="vlabel">Виды:</span>'
 +v.map((x,i)=>'<button class="chip" data-act="view:apply:'+tab+':'+i+'">'+esc(x.name)+'</button><button class="chip x" data-act="view:del:'+tab+':'+i+'" aria-label="Удалить вид '+esc(x.name)+'">×</button>').join('')
 +'<input class="vname" data-f="vname" placeholder="имя вида" maxlength="18" aria-label="Имя нового вида"><button class="chip add" data-act="view:save:'+tab+'">+ сохранить</button></div>';}
function bulkbar(tab,n){if(!n)return '';
 const acts=tab==='batches'?'<button class="btn sm" data-act="bulk:batches:ok">Годна</button><button class="btn sm" data-act="bulk:batches:redye">В перекрас</button>':tab==='defects'?'<button class="btn sm" data-act="bulk:defects:closed">Закрыть</button><button class="btn sm" data-act="bulk:defects:wip">В работу</button>':'<button class="btn sm" data-act="bulk:stock:order">В заявку</button>';
 return '<div class="bulkbar" role="region" aria-label="Массовые действия"><b>'+n+'</b> выбрано '+acts+'<button class="btn sm danger" data-act="bulk:'+tab+':del">Удалить</button><button class="btn sm ghost" data-act="bulk:'+tab+':clear">Снять</button></div>';}
export function renderBatches(ctx){const{ui,sel}=ctx,rows=filterRows('batches',ui),ids=new Set(rows.map(r=>r.id)),m=metrics(rows,ui.target,DB.defects.filter(d=>ids.has(d.batch)));
 const head='<tr><th scope="col" class="ck"><input type="checkbox" data-act="selall:batches"'+(rows.length&&rows.every(r=>sel.has(r.id))?' checked':'')+' aria-label="Выбрать все"></th><th scope="col"></th><th scope="col">Партия</th><th scope="col">Дата</th><th scope="col">Аппарат</th><th scope="col">Тон / оттенок</th><th scope="col">Загрузка</th><th scope="col">ΔE</th><th scope="col">pH</th><th scope="col">Статус</th><th scope="col">RFT</th></tr>';
 const body=rows.map(r=>'<tr draggable="true" data-drag="'+esc(r.id)+'" data-row="'+esc(r.id)+'" class="'+(sel.has(r.id)?'sel':'')+'">'
  +'<td class="ck"><input type="checkbox" data-act="sel:batches:'+esc(r.id)+'"'+(sel.has(r.id)?' checked':'')+' aria-label="Выбрать '+esc(r.id)+'"></td>'
  +'<td class="dh" title="Перетащите для ручного порядка" aria-hidden="true">⠿</td>'
  +'<td><button class="link" data-act="open:batches:'+esc(r.id)+'">'+esc(r.id)+'</button></td><td>'+esc(r.date)+'</td><td>'+esc(r.machine)+'</td>'
  +'<td><span class="tone t-'+r.tone+'">'+TONES[r.tone]+'</span> '+esc(r.shade)+'</td><td>'+r.load+' кг</td>'
  +'<td><span class="de '+(r.dE<=0.8?'good':r.dE<=1?'mid':'bad')+'">'+Number(r.dE).toFixed(2)+'</span></td><td>'+(r.pH||'—')+'</td>'
  +'<td><span class="st s-'+r.status+'">'+STATUS[r.status]+'</span></td><td>'+(r.reworks===0&&r.status==='ok'?'✓':'✗ '+r.reworks)+'</td></tr>').join('');
 return '<h1>Журнал партий</h1><div class="kpis"><div class="kpi"><b>'+m.total+'</b><span>партий</span></div><div class="kpi ok"><b>'+m.rftPct+'%</b><span>RFT</span></div><div class="kpi warn"><b>'+m.rework+'</b><span>доработок</span></div><div class="kpi err"><b>'+m.redye+'</b><span>перекрасов</span></div><div class="kpi"><b>'+m.running+'</b><span>в работе</span></div></div>'
 +'<div class="row"><button class="btn" data-act="new:batches">+ Партия</button><button class="btn ghost" data-act="export:batches">Экспорт CSV</button><span class="muted">Перетаскивайте строки за ⠿ для ручного порядка</span></div>'
 +chips('batches')+bulkbar('batches',sel.size)
 +'<div class="tablewrap"><table class="wide grid-t"><caption class="muted">Партии крашения за выбранный период</caption><thead>'+head+'</thead><tbody>'+(body||'<tr><td colspan="11">Ничего не найдено — измените фильтры</td></tr>')+'</tbody></table></div>';}
export function renderDefects(ctx){const{ui,sel}=ctx,rows=filterRows('defects',ui);
 const cols=['open','wip','closed'].map(st=>{const items=rows.filter(r=>r.status===st);
  return '<div class="kcol" data-drop="'+st+'" aria-label="Колонка '+DSTATUS[st]+'"><h3>'+DSTATUS[st]+' <span class="cnt">'+items.length+'</span></h3>'
  +items.map(r=>'<article class="kcard sev-'+r.sev+'" draggable="true" data-drag="'+esc(r.id)+'" data-row="'+esc(r.id)+'">'
   +'<div class="khead"><input type="checkbox" data-act="sel:defects:'+esc(r.id)+'"'+(sel.has(r.id)?' checked':'')+' aria-label="Выбрать '+esc(r.id)+'"><button class="link" data-act="open:defects:'+esc(r.id)+'">'+esc(r.id)+'</button><span class="sev">'+SEV[r.sev]+'</span></div>'
   +'<b>'+esc(r.type)+'</b><p class="muted">'+esc(r.batch)+' · '+esc(r.cause)+'</p>'
   +'<p class="kloss">Потери: '+r.lossKg+' кг · '+money(r.lossCost)+'</p>'
   +'<label class="muted" for="st-'+esc(r.id)+'">Статус</label><select class="mini" id="st-'+esc(r.id)+'" data-act="status:defects:'+esc(r.id)+'">'+opt(DSTATUS,r.status)+'</select></article>').join('')
  +'</div>';}).join('');
 const loss=rows.reduce((s,r)=>s+r.lossCost,0);
 return '<h1>Брак и перекрасы</h1><div class="kpis"><div class="kpi err"><b>'+rows.length+'</b><span>записей</span></div><div class="kpi warn"><b>'+money(loss)+'</b><span>потери</span></div><div class="kpi"><b>'+rows.reduce((s,r)=>s+r.lossKg,0)+' кг</b><span>материала</span></div><div class="kpi ok"><b>'+rows.filter(r=>r.status==='closed').length+'</b><span>закрыто</span></div></div>'
 +'<div class="row"><button class="btn" data-act="new:defects">+ Дефект</button><button class="btn ghost" data-act="export:defects">Экспорт CSV</button><span class="muted">Перетащите карточку между колонками или смените статус списком</span></div>'
 +chips('defects')+bulkbar('defects',sel.size)+'<div class="kanban">'+cols+'</div>'
 +'<h2>Парето причин</h2>'+paretoSVG(pareto(rows));}
export function renderStock(ctx){const{ui,sel}=ctx,rows=filterRows('stock',ui);
 const low=DB.stock.filter(x=>x.qty<x.min),exp=DB.stock.filter(x=>days(x.expiry)<45);
 const val=DB.stock.reduce((s,x)=>s+x.qty*x.price,0);
 const cats=CATS.map(c=>({k:c,v:DB.stock.filter(x=>x.cat===c).reduce((s,x)=>s+x.qty*x.price,0)})).filter(x=>x.v>0);
 const body=rows.map(r=>{const pct=Math.min(100,+(r.qty/r.max*100).toFixed(1)),d=days(r.expiry);
  return '<tr data-row="'+esc(r.id)+'" class="'+(sel.has(r.id)?'sel':'')+(r.qty<r.min?' low':'')+'">'
  +'<td class="ck"><input type="checkbox" data-act="sel:stock:'+esc(r.id)+'"'+(sel.has(r.id)?' checked':'')+' aria-label="Выбрать '+esc(r.name)+'"></td>'
  +'<td><button class="link" data-act="open:stock:'+esc(r.id)+'">'+esc(r.name)+'</button><br><small class="muted">'+esc(r.lot)+' · '+esc(r.loc)+'</small></td>'
  +'<td>'+esc(r.cat)+'</td><td class="qtycell"><b>'+r.qty+' '+r.unit+'</b><div class="bar" role="img" aria-label="Остаток '+r.qty+' из '+r.max+'"><i data-w="'+pct+'"></i><u data-l="'+Math.min(100,+(r.min/r.max*100).toFixed(1))+'"></u></div><small class="muted">мин '+r.min+' · макс '+r.max+'</small></td>'
  +'<td>'+(r.qty<r.min?'<span class="st s-redye">Ниже минимума</span>':'<span class="st s-ok">Норма</span>')+'</td>'
  +'<td><span class="de '+(d<30?'bad':d<90?'mid':'good')+'">'+d+' дн</span><br><small class="muted">'+esc(r.expiry)+'</small></td>'
  +'<td>'+money(r.qty*r.price)+'</td><td>'+esc(r.hazard)+'</td>'
  +'<td><button class="btn sm" data-act="move:'+esc(r.id)+':in">Приход</button> <button class="btn sm ghost" data-act="move:'+esc(r.id)+':out">Расход</button></td></tr>';}).join('');
 return '<h1>Склад химикатов</h1><div class="kpis"><div class="kpi"><b>'+DB.stock.length+'</b><span>позиций</span></div><div class="kpi ok"><b>'+money(val)+'</b><span>стоимость</span></div><div class="kpi err"><b>'+low.length+'</b><span>ниже минимума</span></div><div class="kpi warn"><b>'+exp.length+'</b><span>срок &lt; 45 дн</span></div></div>'
 +'<div class="row"><button class="btn" data-act="new:stock">+ Позиция</button><button class="btn ghost" data-act="export:stock">Экспорт CSV</button><button class="btn ghost" data-act="consume">Расход по программе</button></div>'
 +chips('stock')+bulkbar('stock',sel.size)
 +'<div class="tablewrap"><table class="wide grid-t"><caption class="muted">Остатки, сроки и движения</caption><thead><tr><th scope="col" class="ck"></th><th scope="col">Наименование</th><th scope="col">Категория</th><th scope="col">Остаток</th><th scope="col">Статус</th><th scope="col">Срок</th><th scope="col">Сумма</th><th scope="col">Опасность</th><th scope="col">Движение</th></tr></thead><tbody>'+(body||'<tr><td colspan="9">Ничего не найдено</td></tr>')+'</tbody></table></div>'
 +'<div class="split"><div><h2>Структура запаса</h2>'+donut(cats)+'<div class="legend">'+cats.map((c,i)=>'<span><i data-bg="'+HUES[i%8]+'"></i>'+esc(c.k)+'</span>').join('')+'</div></div>'
 +'<div><h2>Последние движения</h2><div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Дата</th><th scope="col">Позиция</th><th scope="col">Тип</th><th scope="col">Кол-во</th><th scope="col">Документ</th></tr></thead><tbody>'
 +DB.moves.slice(-10).reverse().map(m=>{const it=DB.stock.find(x=>x.id===m.item);return '<tr><td>'+esc(m.date)+'</td><td>'+esc(it?it.name:m.item)+'</td><td><span class="st '+(m.type==='Приход'?'s-ok':m.type==='Списание'?'s-redye':'s-run')+'">'+esc(m.type)+'</span></td><td>'+m.qty+'</td><td>'+esc(m.doc)+'</td></tr>';}).join('')
 +'</tbody></table></div></div></div>';}
export function renderKPI(ctx){const{ui}=ctx,rows=filterRows('batches',ui),ids=new Set(rows.map(b=>b.id)),defs=DB.defects.filter(d=>ids.has(d.batch)),m=metrics(rows,ui.target,defs);
 const worst=rows.filter(b=>b.status!=='ok'&&b.status!=='run').sort((a,b)=>b.cost-a.cost).slice(0,6);
 return '<h1>KPI right-first-time</h1><div class="row"><button class="btn ghost" data-act="export:kpi">Экспорт отчёта</button><button class="btn ghost" data-act="print">Печать</button><span class="muted">Цель RFT меняется ползунком на панели управления</span></div>'
 +'<div class="split kpi-top"><div>'+gauge(m.rftPct,m.target,ui.accent)+'</div><div class="kpis col">'
 +'<div class="kpi '+(m.gap>=0?'ok':'err')+'"><b>'+(m.gap>=0?'+':'')+m.gap+' п.п.</b><span>к цели '+m.target+'%</span></div>'
 +'<div class="kpi"><b>'+m.dE+'</b><span>средний ΔE2000</span></div><div class="kpi"><b>'+m.wash+'</b><span>стирка, балл</span></div>'
 +'<div class="kpi"><b>'+m.costKg+'</b><span>BYN / кг</span></div><div class="kpi"><b>'+m.waterKg+'</b><span>л воды / кг</span></div>'
 +'<div class="kpi"><b>'+m.steamKg+'</b><span>кг пара / кг</span></div><div class="kpi err"><b>'+money(m.loss)+'</b><span>потери от брака</span></div></div></div>'
 +'<h2>Динамика по неделям</h2>'+trend(m.weeks)+'<div class="legend"><span><i data-bg="'+HUES[0]+'"></i>RFT, %</span><span><i data-bg="'+HUES[2]+'"></i>переработки, % (пунктир)</span></div>'
 +'<h2>Распределение ΔE</h2>'+hist(rows)
 +'<div class="split"><div><h2>По аппаратам</h2>'+hbars(m.byMachine,'%')+'</div><div><h2>По тонам</h2>'+hbars(m.byTone.map(x=>({...x,k:TONES[x.k]||x.k})),'%')+'</div></div>'
 +'<h2>По операторам</h2>'+hbars(m.byOperator,'%')
 +'<h2>Парето дефектов</h2>'+paretoSVG(pareto(defs))
 +'<h2>Самые дорогие переработки</h2><div class="tablewrap"><table class="wide grid-t"><thead><tr><th scope="col">Партия</th><th scope="col">Оттенок</th><th scope="col">Статус</th><th scope="col">ΔE</th><th scope="col">Переработок</th><th scope="col">Себестоимость</th></tr></thead><tbody>'
 +(worst.map(b=>'<tr><td><button class="link" data-act="open:batches:'+esc(b.id)+'">'+esc(b.id)+'</button></td><td>'+esc(b.shade)+'</td><td><span class="st s-'+b.status+'">'+STATUS[b.status]+'</span></td><td>'+Number(b.dE).toFixed(2)+'</td><td>'+b.reworks+'</td><td>'+money(b.cost)+'</td></tr>').join('')||'<tr><td colspan="6">Переработок нет — отличный период</td></tr>')
 +'</tbody></table></div>';}
const SCHEMA={
 batches:[['id','Партия','text'],['date','Дата','date'],['machine','Аппарат','sel:M'],['program','Программа','sel:P'],['tone','Тон','sel:T'],['shade','Оттенок','text'],['load','Загрузка, кг','number'],['dE','ΔE2000','step'],['pH','pH','step'],['wash','Стирка, балл','step'],['rub','Трение, балл','step'],['status','Статус','sel:S'],['operator','Оператор','sel:O'],['reworks','Переработок','number'],['note','Примечание','area']],
 defects:[['batch','Партия','sel:B'],['date','Дата','date'],['type','Дефект','sel:D'],['sev','Тяжесть','sel:V'],['cause','Причина','sel:C'],['action','Корректирующее действие','area'],['owner','Ответственный','sel:O'],['status','Статус','sel:W'],['lossKg','Потери, кг','number'],['lossCost','Потери, BYN','number']],
 stock:[['name','Наименование','text'],['cat','Категория','sel:K'],['unit','Ед.','sel:U'],['qty','Остаток','step'],['min','Минимум','number'],['max','Максимум','number'],['lot','Партия поставщика','text'],['expiry','Годен до','date'],['supplier','Поставщик','text'],['price','Цена за ед., BYN','step'],['loc','Зона хранения','text'],['hazard','Опасность','text']]};
function field(f,r){const[k,label,t]=f,v=r?r[k]:'';
 if(t==='area')return '<label>'+label+'<textarea data-f="'+k+'">'+esc(v)+'</textarea></label>';
 if(t.startsWith('sel:')){const m={M:Object.fromEntries(MACHINES.map(x=>[x.id,x.name])),P:{6:'6 · светлый',10:'10 · средний',12:'12 · тёмный',14:'14 · чёрный'},T:TONES,S:STATUS,O:Object.fromEntries(OPERATORS.map(x=>[x,x])),B:Object.fromEntries(DB.batches.map(x=>[x.id,x.id+' · '+x.shade])),D:Object.fromEntries(DTYPES.map(x=>[x,x])),V:SEV,C:Object.fromEntries(CAUSES.map(x=>[x,x])),W:DSTATUS,K:Object.fromEntries(CATS.map(x=>[x,x])),U:Object.fromEntries(UNITS.map(x=>[x,x]))}[t.slice(4)];
  return '<label>'+label+'<select data-f="'+k+'">'+Object.entries(m).map(([kk,tt])=>'<option value="'+esc(kk)+'"'+(String(v)===String(kk)?' selected':'')+'>'+esc(tt)+'</option>').join('')+'</select></label>';}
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
  extra='<h3>Движения</h3><div class="tablewrap"><table class="grid-t"><tbody>'+(mv.map(m=>'<tr><td>'+esc(m.date)+'</td><td>'+esc(m.type)+'</td><td>'+m.qty+'</td><td>'+esc(m.doc)+'</td></tr>').join('')||'<tr><td>Нет движений</td></tr>')+'</tbody></table></div>'
  +'<div class="row tight"><button class="btn sm" data-act="move:'+esc(r.id)+':in">Приход</button><button class="btn sm ghost" data-act="move:'+esc(r.id)+':out">Расход</button><button class="btn sm ghost" data-act="move:'+esc(r.id)+':write">Списание</button></div>';}
 return '<div class="dhead"><h2>'+title+'</h2><button class="icon" data-act="drawer:close" aria-label="Закрыть карточку">✕</button></div>'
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
export function consumeCalc(prog,vol,load,dyeId){const d=DOSES[prog]||DOSES[10],rows=[];
 NEEDMAP.forEach(([k,name,mult])=>{const kg=+(d[k]*vol/1000*mult).toFixed(2);const it=DB.stock.find(x=>x.name===name);rows.push({name,kg,it,ok:!!it&&it.qty>=kg});});
 const dyeKg=+(d.dye/100*load).toFixed(3),di=DB.stock.find(x=>x.id===dyeId);rows.push({name:di?di.name:'Краситель',kg:dyeKg,it:di,ok:!!di&&di.qty>=dyeKg});
 return rows;}
export function applyConsume(rows,doc,user){snap('списание по программе');
 rows.forEach(r=>{if(!r.it)return;r.it.qty=+(r.it.qty-r.kg).toFixed(2);DB.moves.push({id:uid('M'),date:iso(today()),item:r.it.id,type:'Расход',qty:r.kg,doc:doc||'',note:'Программа',user:user||OPERATORS[0]});});
 save();}
export function saveForm(col,id,data){
 ['load','dE','pH','wash','rub','reworks','qty','min','max','price','lossKg','lossCost','program'].forEach(k=>{if(k in data)data[k]=parseFloat(data[k])||0;});
 if(id){const r=DB[col].find(x=>x.id===id);snap('изменение '+(r.id||r.name));Object.assign(r,data);if(col==='batches')calcBatch(r);}
 else{snap('создание записи');const rec=Object.assign({},data);
  rec.id=col==='batches'?(data.id||uid('П-')):col==='defects'?uid('Б-'):uid('X');
  if(!rec.date)rec.date=iso(today());
  if(col==='batches')calcBatch(rec);
  if(col==='stock'){rec.qty=+rec.qty||0;}
  DB[col].unshift(rec);}
 save();}
export function applyMove(id,type,data){const it=DB.stock.find(x=>x.id===id);snap(type+' '+it.name);
 const q=Math.abs(parseFloat(data.qty)||0);
 it.qty=+(type==='in'?it.qty+q:Math.max(0,it.qty-q)).toFixed(2);
 DB.moves.push({id:uid('M'),date:iso(today()),item:id,type:{in:'Приход',out:'Расход',write:'Списание'}[type],qty:q,doc:data.doc||'',note:data.note||'',user:data.user||OPERATORS[0]});
 save();}
const csvCell=v=>{const s=String(v??'').replace(/;/g,',');return /^[=+\-@\t\r]/.test(s)?"'"+s:s;};
export function csv(tab,rows){
 const cols=tab==='batches'?['id','date','machine','program','tone','shade','load','dE','pH','wash','rub','status','operator','reworks','water','steam','cost']:tab==='defects'?['id','batch','type','sev','cause','action','owner','status','lossKg','lossCost','date']:['id','name','cat','unit','qty','min','max','lot','expiry','supplier','price','loc','hazard'];
 return '\ufeff'+cols.join(';')+'\n'+rows.map(r=>cols.map(c=>csvCell(r[c])).join(';')).join('\n');}
