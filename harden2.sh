set -e
cd ~/chromateka-polesia

cat > public/assets/ops.js <<'EOF'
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
 +'<h2>Парето дефектов</h2>'+paretoSVG(defs)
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
EOF

cat > public/assets/studio.js <<'EOF'
import {PROGRAMS,norm,CHEM} from './pdata.js';
import {validate,autofix,DEFAULTS,RULES} from './validate.js';
import {profileSVG,barsSVG,phases,resources} from './charts.js';
import {DB,save,snap,undo,reseed,randomize,MACHINES,TONES,STATUS,DSTATUS,CATS,metrics} from './opsdata.js';
import {gauge,HUES} from './opscharts.js';
import * as OPS from './ops.js';
const $=s=>document.querySelector(s),$$=s=>[...document.querySelectorAll(s)];
const esc=s=>String(s??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const LS={get:(k,d)=>{try{const v=JSON.parse(localStorage.getItem(k));return v??d}catch{return d}},set:(k,v)=>{try{localStorage.setItem(k,JSON.stringify(v))}catch{}}};
let cfg=Object.assign({},DEFAULTS,LS.get('cfg',{}));
let store=LS.get('progs',null)||JSON.parse(JSON.stringify(PROGRAMS));
let cur=0,csrf='',dragId=null,lastFocus=null;
const ui=Object.assign({q:'',machine:'',status:'',period:'90',sort:'date-desc',density:1,scale:100,target:85,problem:false,motion:true,accent:'#0e9aa7',tab:'dash'},LS.get('ui',{}));
const sel=new Set();
const P=()=>store[cur],F=()=>validate(P(),cfg);
const TABS=[['dash','Обзор'],['batches','Журнал партий'],['defects','Брак / перекрасы'],['stock','Склад'],['kpi','KPI RFT'],['prog','Программы'],['valid','Валидатор'],['grad','Градиенты'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал проверок'],['set','Настройки']];
const SORTS={batches:[['date-desc','Дата ↓'],['date-asc','Дата ↑'],['load-desc','Загрузка ↓'],['dE-desc','ΔE ↓'],['id-asc','№ ↑'],['manual','Ручной порядок']],defects:[['date-desc','Дата ↓'],['loss-desc','Потери ↓'],['id-asc','№ ↑']],stock:[['value-desc','Сумма ↓'],['qty-asc','Остаток ↑'],['exp-asc','Срок ↑'],['id-asc','Код ↑']]};
function applyStyles(root){const r=root||document;
 r.querySelectorAll('[data-w]').forEach(el=>{el.style.width=el.dataset.w+'%';});
 r.querySelectorAll('[data-l]').forEach(el=>{el.style.left=el.dataset.l+'%';});
 r.querySelectorAll('[data-bg]').forEach(el=>{el.style.background=el.dataset.bg;});}
function toast(msg,undoable){const t=$('#toast');t.innerHTML='<span>'+esc(msg)+'</span>'+(undoable?'<button data-act="undo">Отменить</button>':'');t.classList.add('on');clearTimeout(t._h);t._h=setTimeout(()=>t.classList.remove('on'),undoable?8000:2600);}
function openDrawer(html){lastFocus=document.activeElement;$('#drawer').innerHTML=html;applyStyles($('#drawer'));$('#drawer').classList.add('on');$('#scrim').classList.add('on');
 ['header','main','footer'].forEach(t=>{const el=document.querySelector(t);if(el)el.setAttribute('inert','');});
 const f=$('#drawer').querySelector('input,select,textarea,button');if(f)f.focus();}
function closeDrawer(){if(!$('#drawer').classList.contains('on'))return;$('#drawer').classList.remove('on');$('#scrim').classList.remove('on');
 ['header','main','footer'].forEach(t=>{const el=document.querySelector(t);if(el)el.removeAttribute('inert');});
 if(lastFocus&&lastFocus.isConnected)lastFocus.focus();}
function ctlFill(){
 const m=$('#ctl [data-ctl=machine]');m.innerHTML='<option value="">Все аппараты</option>'+MACHINES.map(x=>'<option value="'+x.id+'">'+esc(x.name)+'</option>').join('');m.value=ui.machine;
 const s=$('#ctl [data-ctl=status]');
 const opts=ui.tab==='batches'?Object.entries(STATUS):ui.tab==='defects'?Object.entries(DSTATUS):ui.tab==='stock'?CATS.map(c=>[c,c]):[];
 s.innerHTML='<option value="">Все</option>'+opts.map(([k,v])=>'<option value="'+esc(k)+'">'+esc(v)+'</option>').join('');s.value=ui.status;s.disabled=!opts.length;
 const so=$('#ctl [data-ctl=sort]'),list=SORTS[ui.tab]||SORTS.batches;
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
 document.body.classList.toggle('no-motion',!ui.motion);}
function tabs(){$('#tabs').innerHTML=TABS.map(([k,t])=>'<button role="tab" id="tab-'+k+'" data-t="'+k+'" aria-controls="p-'+k+'" aria-selected="'+(k===ui.tab)+'" tabindex="'+(k===ui.tab?'0':'-1')+'"'+(k===ui.tab?' class="on"':'')+'>'+t+'</button>').join('');
 $$('.spanel').forEach(s=>{s.classList.toggle('on',s.dataset.p===ui.tab);s.setAttribute('aria-labelledby','tab-'+s.dataset.p);});}
function keepScroll(fn){const w=$('.spanel.on .tablewrap');const y=w?w.scrollTop:0,x=w?w.scrollLeft:0;fn();const w2=$('.spanel.on .tablewrap');if(w2){w2.scrollTop=y;w2.scrollLeft=x;}}
function render(){
 ctlFill();tabs();
 const ctx={ui,sel,cfg},el=$('.spanel.on');if(!el)return;
 keepScroll(()=>{
  if(ui.tab==='batches')el.innerHTML=OPS.renderBatches(ctx);
  else if(ui.tab==='defects')el.innerHTML=OPS.renderDefects(ctx);
  else if(ui.tab==='stock')el.innerHTML=OPS.renderStock(ctx);
  else if(ui.tab==='kpi')el.innerHTML=OPS.renderKPI(ctx);
  else legacy(el);
  applyStyles(el);
 });}
function selProg(){return '<div class="row tight"><label for="psel">Программа</label><select id="psel" data-act="progsel">'+store.map((p,i)=>'<option value="'+i+'"'+(i===cur?' selected':'')+'>'+esc(p.name)+'</option>').join('')+'</select><button class="btn ghost" data-act="reval">Проверить</button></div>';}
function logRun(){const f=F(),j=LS.get('journal',[]);j.unshift({t:new Date().toLocaleString('ru-RU'),p:P().name,e:f.filter(x=>x.sev==='error').length,w:f.filter(x=>x.sev==='warn').length});LS.set('journal',j.slice(0,60));}
function findings(){const f=F();return f.length?f.map(x=>'<div class="finding '+x.sev+'"><span class="step">шаг '+x.n+'</span><span class="code">'+x.code+'</span> <b>'+(x.sev==='error'?'Ошибка':'Предупреждение')+'</b><br>'+esc(x.msg)+(x.fix?' <em>· автоисправимо</em>':'')+'</div>').join(''):'<div class="hintbox">✓ Замечаний нет — программа соответствует правилам.</div>';}
function stepTable(){const f=F(),bad=new Set(f.filter(x=>x.sev==='error').map(x=>x.n)),wr=new Set(f.filter(x=>x.sev==='warn').map(x=>x.n));
 return '<div class="tablewrap"><table class="wide grid-t"><thead><tr><th scope="col">№</th><th scope="col">Тип</th><th scope="col">Параметры</th></tr></thead><tbody>'+norm(P()).map(s=>{let d='';
  if(s.fn==='start'||s.fn==='end')d='системная';
  else if(s.fn==='call')d='вызов: '+(CHEM[s.chem]||s.chem)+' → '+s.target;
  else if(s.fn==='transfer')d=s.temp+' °C, '+s.level+' см, '+s.min+' мин';
  else if(s.fn==='temp')d=s.temp+' °C, градиент '+s.grad+', выдержка '+(s.hold===null?'—':s.hold)+' мин · '+s.label;
  else if(s.fn==='dose')d=s.tank+', '+(s.grad>0?'градиент '+s.grad:'ЛИНЕЙНО '+s.min+' мин')+', '+s.temp+' °C, '+(s.medium==='fresh'?'свежая вода':'КРАСИЛЬНАЯ ВАННА');
  else d=(s.mode==='full'?'ПОЛНЫЙ':'частичный')+', '+s.min+' мин, насос '+s.pump;
  const pb=P().pb&&P().pb[s.n]?'<br><small class="muted">ПБ: '+P().pb[s.n][0]+' °C / '+P().pb[s.n][1]+' см</small>':'';
  return '<tr class="'+(bad.has(s.n)?'bad':wr.has(s.n)?'warnc':'')+'"><td>'+String(s.n).padStart(3,'0')+'</td><td>'+s.fn+'</td><td>'+esc(d)+pb+'</td></tr>';}).join('')+'</tbody></table></div>';}
function legacy(el){
 if(ui.tab==='dash'){const bs=OPS.filterRows('batches',ui),ids=new Set(bs.map(b=>b.id)),m=metrics(bs,ui.target,DB.defects.filter(d=>ids.has(d.batch))),f=F(),low=DB.stock.filter(x=>x.qty<x.min).length,open=DB.defects.filter(d=>d.status!=='closed').length;
  el.innerHTML='<h1>Обзор лаборатории</h1><div class="kpis"><div class="kpi ok"><b>'+m.rftPct+'%</b><span>right-first-time</span></div><div class="kpi"><b>'+m.total+'</b><span>партий за период</span></div><div class="kpi warn"><b>'+open+'</b><span>открытых дефектов</span></div><div class="kpi err"><b>'+low+'</b><span>позиций ниже мин.</span></div><div class="kpi"><b>'+m.dE+'</b><span>средний ΔE</span></div><div class="kpi '+(f.filter(x=>x.sev==='error').length?'err':'ok')+'"><b>'+f.filter(x=>x.sev==='error').length+'</b><span>ошибок в программе</span></div></div>'
  +'<div class="split kpi-top"><div>'+gauge(m.rftPct,m.target,ui.accent)+'</div><div><h2>Текущая программа</h2>'+selProg()+'<p class="muted">'+esc(P().name)+' · '+norm(P()).length+' шагов</p>'+profileSVG(P())+'</div></div>'
  +'<div class="hintbox">Панель управления сверху действует на все вкладки: поиск, фильтры, период, сортировка, плотность, масштаб, цель RFT и акцент применяются мгновенно.</div>';}
 if(ui.tab==='prog'){el.innerHTML='<h1>Программы T858</h1>'+selProg()+'<div class="row tight"><button class="btn" data-act="fix">Автоисправление</button><button class="btn ghost" data-act="exp">Экспорт JSON</button><button class="btn ghost" data-act="saveprog">Сохранить</button></div>'+findings()+'<h2>Шаги</h2>'+stepTable()+'<h2>Импорт JSON</h2><textarea id="imp" placeholder="Вставьте JSON программы" aria-label="JSON программы"></textarea><p class="cta"><button class="btn ghost" data-act="doimp">Импортировать</button></p>';}
 if(ui.tab==='valid'){el.innerHTML='<h1>Валидатор</h1>'+selProg()+findings()+'<h2>Свод правил</h2><div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Код</th><th scope="col">Правило</th></tr></thead><tbody>'+RULES.map(r=>'<tr><td>'+r[0]+'</td><td>'+r[1]+'</td></tr>').join('')+'</tbody></table></div>';}
 if(ui.tab==='grad'){el.innerHTML='<h1>Калькулятор градиентов</h1><div class="grid2"><label>От, °C<input id="t1" type="number" value="20"></label><label>До, °C<input id="t2" type="number" value="60"></label><label>Градиент, °C/мин<input id="g1" type="number" value="2" step="0.5"></label><label>Тон<select id="tone"><option value="light">светлый</option><option value="medium" selected>средний</option><option value="dark">тёмный</option><option value="black">чёрный</option></select></label></div><p class="cta"><button class="btn" data-act="gc">Рассчитать</button></p><div id="gout"></div>';gcalc();}
 if(ui.tab==='charts'){el.innerHTML='<h1>Графики программы</h1>'+selProg()+'<h2>Температурный профиль</h2>'+profileSVG(P())+'<h2>Время по фазам</h2>'+barsSVG(phases(P()))+'<h2>Ресурсы</h2><div class="kpis">'+Object.entries(resources(P())).map(([k,v])=>'<div class="kpi"><b>'+v+'</b><span>'+k+'</span></div>').join('')+'</div>';}
 if(ui.tab==='rec')recPanel();
 if(ui.tab==='log'){const j=LS.get('journal',[]);el.innerHTML='<h1>Журнал проверок</h1><div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Время</th><th scope="col">Программа</th><th scope="col">Ошибки</th><th scope="col">Предупр.</th></tr></thead><tbody>'+(j.map(x=>'<tr><td>'+esc(x.t)+'</td><td>'+esc(x.p)+'</td><td>'+x.e+'</td><td>'+x.w+'</td></tr>').join('')||'<tr><td colspan="4">Пусто</td></tr>')+'</tbody></table></div><p class="cta"><button class="btn ghost" data-act="clrlog">Очистить</button></p>';}
 if(ui.tab==='set'){el.innerHTML='<h1>Настройки валидатора</h1><div class="grid2"><label>Макс. температура, °C<input id="s1" type="number" value="'+cfg.maxTemp+'"></label><label>Макс. градиент<input id="s2" type="number" step="0.5" value="'+cfg.maxGrad+'"></label><label>Мин. миграция, мин<input id="s3" type="number" value="'+cfg.minMigration+'"></label><label>Мыловка от, °C<input id="s4" type="number" value="'+cfg.soapMin+'"></label></div><p class="cta"><button class="btn" data-act="ssave">Сохранить</button> <button class="btn ghost" data-act="sreset">Сбросить программы</button> <button class="btn danger" data-act="reseed">Пересоздать демо-данные</button></p>';}}
function gcalc(){const t1=+$('#t1').value,t2=+$('#t2').value,g=+$('#g1').value||1,tone=$('#tone').value,dT=Math.abs(t2-t1);
 $('#gout').innerHTML='<div class="kpis"><div class="kpi"><b>'+dT+' °C</b><span>перепад</span></div><div class="kpi"><b>'+(dT/g).toFixed(1)+' мин</b><span>время выхода</span></div></div>'
 +'<div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Градиент</th><th scope="col">Время</th><th scope="col">Оценка</th></tr></thead><tbody>'+[1,1.5,2,2.5,3,4].map(x=>'<tr><td>'+x+' °C/мин</td><td>'+(dT/x).toFixed(1)+' мин</td><td>'+(x>cfg.maxGrad?'выше нормы':'в норме')+'</td></tr>').join('')+'</tbody></table></div>'
 +'<div class="tablewrap"><table class="grid-t"><tbody><tr><th scope="row">Дозирование</th><td>'+cfg.minDose[tone]+' мин</td></tr><tr><th scope="row">Фиксация</th><td>'+cfg.minFix[tone]+' мин</td></tr><tr><th scope="row">Миграция</th><td>'+cfg.minMigration+' мин</td></tr><tr><th scope="row">Мыловка</th><td>'+cfg.soapMin+'–'+cfg.soapMax+' °C</td></tr></tbody></table></div>'
 +'<div class="hintbox">При изотерме дозирование ведётся по времени, градиент 0. Охлаждение ограничено расходом охлаждающей воды.</div>';}
async function recPanel(){const el=$('[data-p=rec]');el.innerHTML='<h1>Рецептуры</h1><div id="rlist" class="muted">Загрузка…</div><form id="rf" class="panelbox"><label>Название<input id="rn"></label><label>Тон<input id="rt"></label><label>Фиксация<input id="rfx"></label><p class="cta"><button class="btn">Добавить</button></p></form>';
 try{const j=await(await fetch('/api/recipes')).json();
  $('#rlist').innerHTML='<div class="tablewrap"><table class="wide grid-t"><thead><tr><th scope="col">ID</th><th scope="col">Название</th><th scope="col">Тон</th><th scope="col">Фиксация</th><th scope="col"></th></tr></thead><tbody>'+((j.items||[]).map(x=>'<tr><td>'+esc(x.id)+'</td><td>'+esc(x.name)+'</td><td>'+esc(x.tone)+'</td><td>'+esc(x.fix)+'</td><td><button class="btn sm danger" data-act="recdel:'+esc(x.id)+'" aria-label="Удалить '+esc(x.name)+'">×</button></td></tr>').join('')||'<tr><td colspan="5">Пусто</td></tr>')+'</tbody></table></div>';
 }catch{$('#rlist').textContent='Недоступно';}
 $('#rf').onsubmit=async e=>{e.preventDefault();await fetch('/api/recipes',{method:'POST',headers:{'Content-Type':'application/json','X-CSRF':csrf},body:JSON.stringify({name:$('#rn').value,tone:$('#rt').value,fix:$('#rfx').value})});toast('Рецептура добавлена');recPanel();};}
function download(name,text,type){const b=new Blob([text],{type:type||'text/plain;charset=utf-8'});const a=document.createElement('a');a.href=URL.createObjectURL(b);a.download=name;document.body.appendChild(a);a.click();setTimeout(()=>{URL.revokeObjectURL(a.href);a.remove();},300);}
function bulk(act){const col=ui.tab,ids=[...sel];if(!ids.length)return;
 if(act==='clear'){sel.clear();render();return;}
 snap('массовое действие');
 if(act==='del'){DB[col]=DB[col].filter(r=>!ids.includes(r.id));}
 else if(col==='stock'&&act==='order'){const names=DB.stock.filter(r=>ids.includes(r.id)).map(r=>r.name+' — '+Math.max(0,r.max-r.qty)+' '+r.unit);download('zayavka.txt','Заявка на пополнение\n'+names.join('\n'));toast('Заявка сформирована');sel.clear();save();render();return;}
 else DB[col].forEach(r=>{if(ids.includes(r.id)){r.status=act;if(col==='batches'&&act==='ok')r.reworks=0;}});
 save();sel.clear();render();toast('Изменено записей: '+ids.length,true);}
document.addEventListener('click',async e=>{
 if(e.target.id==='scrim'){closeDrawer();return;}
 const t=e.target.closest('[data-act]');if(!t)return;
 const a=t.dataset.act,p=a.split(':');
 if(p[0]==='drawer'){closeDrawer();return;}
 if(p[0]==='undo'){const l=undo();toast(l?'Отменено: '+l:'Нечего отменять');render();return;}
 if(p[0]==='logout'){await fetch('/api/logout',{method:'POST'});toast('Вы вышли');gate();return;}
 if(p[0]==='reset'){Object.assign(ui,{q:'',machine:'',status:'',period:'90',sort:'date-desc',problem:false});sel.clear();LS.set('ui',ui);render();toast('Фильтры сброшены');return;}
 if(p[0]==='randomize'){snap('демо-данные');randomize();render();toast('Сгенерирован новый демо-набор',true);return;}
 if(p[0]==='reseed'){snap('пересоздание');reseed();render();toast('Данные пересозданы',true);return;}
 if(p[0]==='print'){window.print();return;}
 if(p[0]==='sel'){sel.has(p[2])?sel.delete(p[2]):sel.add(p[2]);render();return;}
 if(p[0]==='selall'){const rows=OPS.filterRows(ui.tab,ui);const all=rows.every(r=>sel.has(r.id));rows.forEach(r=>all?sel.delete(r.id):sel.add(r.id));render();return;}
 if(p[0]==='bulk'){bulk(p[2]);return;}
 if(p[0]==='new'){sel.clear();openDrawer(OPS.drawerHTML(p[1],null));return;}
 if(p[0]==='open'){openDrawer(OPS.drawerHTML(p[1],p[2]));return;}
 if(p[0]==='newdef'){closeDrawer();openDrawer(OPS.drawerHTML('defects',null));const s=$('#drawer [data-f=batch]');if(s)s.value=p[1];return;}
 if(p[0]==='del'){snap('удаление');DB[p[1]]=DB[p[1]].filter(r=>r.id!==p[2]);save();closeDrawer();render();toast('Запись удалена',true);return;}
 if(p[0]==='move'){openDrawer(OPS.moveHTML(p[1],p[2]));return;}
 if(p[0]==='consume'){openDrawer(OPS.consumeHTML());return;}
 if(p[0]==='export'){
  if(p[1]==='kpi'){const rows=OPS.filterRows('batches',ui),ids=new Set(rows.map(b=>b.id));download('kpi-rft.json',JSON.stringify(metrics(rows,ui.target,DB.defects.filter(d=>ids.has(d.batch))),null,2),'application/json');toast('Отчёт KPI выгружен');return;}
  download(p[1]+'.csv',OPS.csv(p[1],OPS.filterRows(p[1],ui)),'text/csv;charset=utf-8');toast('CSV выгружен');return;}
 if(p[0]==='view'){const tab=p[1],i=+p[2];
  if(a.startsWith('view:save')){const inp=$('.spanel.on .vname');const name=(inp&&inp.value.trim())||('Вид '+((DB.views[tab]||[]).length+1));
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
 if(s&&s.dataset.act.startsWith('status:')){const[,col,id]=s.dataset.act.split(':');snap('смена статуса');const r=DB[col].find(x=>x.id===id);if(r){r.status=s.value;save();render();toast('Статус обновлён',true);}return;}
 if(s&&s.dataset.act==='progsel'){cur=+s.value;render();return;}
});
document.addEventListener('input',e=>{
 const c=e.target.closest('[data-ctl]');if(!c)return;const k=c.dataset.ctl;
 if(c.type==='range'||c.type==='color'||c.type==='search'){ui[k]=c.type==='range'?+c.value:c.value;LS.set('ui',ui);
  if(k==='density'||k==='scale'||k==='accent'||k==='motion'){ctlFill();if(k==='accent')render();}else render();}
});
document.addEventListener('submit',e=>{
 e.preventDefault();const f=e.target;
 if(f.id==='dform'){const data={};f.querySelectorAll('[data-f]').forEach(i=>data[i.dataset.f]=i.value);OPS.saveForm(f.dataset.col,f.dataset.id,data);closeDrawer();render();toast('Сохранено',true);return;}
 if(f.id==='mform'){const data={};f.querySelectorAll('[data-f]').forEach(i=>data[i.dataset.f]=i.value);OPS.applyMove(f.dataset.id,f.dataset.type,data);closeDrawer();render();toast('Движение проведено',true);return;}
 if(f.id==='cform'){const g=k=>f.querySelector('[data-f='+k+']');const rows=OPS.consumeCalc(g('prog').value,+g('vol').value,+g('load').value,g('dye').value);
  const miss=rows.filter(r=>!r.ok);
  $('#cout').innerHTML='<div class="tablewrap"><table class="grid-t"><thead><tr><th scope="col">Химикат</th><th scope="col">Требуется</th><th scope="col">Остаток</th><th scope="col">Статус</th></tr></thead><tbody>'+rows.map(r=>'<tr><td>'+esc(r.name)+'</td><td>'+r.kg+' кг</td><td>'+(r.it?r.it.qty:'—')+'</td><td>'+(r.ok?'<span class="st s-ok">достаточно</span>':'<span class="st s-redye">не хватает</span>')+'</td></tr>').join('')+'</tbody></table></div>'
   +(miss.length?'<div class="hintbox">Не хватает: '+miss.map(r=>esc(r.name)).join(', ')+' — списание выполнено только по доступным позициям.</div>':'');
  OPS.applyConsume(rows.filter(r=>r.ok),'Программа '+g('prog').value,'Лаборатория');render();toast('Списание проведено',true);return;}
});
document.addEventListener('dragstart',e=>{const r=e.target.closest('[data-drag]');if(!r)return;dragId=r.dataset.drag;r.classList.add('dragging');e.dataTransfer.effectAllowed='move';try{e.dataTransfer.setData('text/plain',dragId)}catch{}});
document.addEventListener('dragend',()=>{$$('.dragging').forEach(x=>x.classList.remove('dragging'));$$('.dragover').forEach(x=>x.classList.remove('dragover'));$$('.kcol.over').forEach(x=>x.classList.remove('over'));dragId=null;});
document.addEventListener('dragover',e=>{const col=e.target.closest('[data-drop]');if(col){e.preventDefault();col.classList.add('over');return;}
 const row=e.target.closest('[data-row]');if(row&&dragId&&ui.tab==='batches'){e.preventDefault();row.classList.add('dragover');}});
document.addEventListener('dragleave',e=>{const row=e.target.closest('[data-row]');if(row)row.classList.remove('dragover');const col=e.target.closest('[data-drop]');if(col)col.classList.remove('over');});
document.addEventListener('drop',e=>{
 const col=e.target.closest('[data-drop]');
 if(col&&dragId){e.preventDefault();snap('перенос карточки');const r=DB.defects.find(x=>x.id===dragId);
  if(r&&r.status!==col.dataset.drop){r.status=col.dataset.drop;save();render();toast('Перенесено: '+col.dataset.drop,true);}else render();return;}
 const row=e.target.closest('[data-row]');
 if(row&&dragId&&ui.tab==='batches'){e.preventDefault();const to=row.dataset.row;
  if(to!==dragId){snap('порядок строк');const a=DB.batches.findIndex(x=>x.id===dragId),b=DB.batches.findIndex(x=>x.id===to);const[m]=DB.batches.splice(a,1);DB.batches.splice(b,0,m);
   ui.sort='manual';LS.set('ui',ui);save();render();toast('Порядок изменён',true);}else render();}
});
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'){closeDrawer();return;}
 if(e.key!=='Tab')return;const d=$('#drawer');if(!d.classList.contains('on'))return;
 const f=[...d.querySelectorAll('a[href],button:not([disabled]),input,select,textarea,[tabindex]:not([tabindex="-1"])')].filter(x=>x.offsetParent!==null);
 if(!f.length)return;const first=f[0],last=f[f.length-1];
 if(e.shiftKey&&document.activeElement===first){e.preventDefault();last.focus();}
 else if(!e.shiftKey&&document.activeElement===last){e.preventDefault();first.focus();}
});
$('#tabs').addEventListener('click',e=>{const b=e.target.closest('button[data-t]');if(!b)return;ui.tab=b.dataset.t;sel.clear();LS.set('ui',ui);render();});
$('#tabs').addEventListener('keydown',e=>{
 if(!['ArrowLeft','ArrowRight','Home','End'].includes(e.key))return;
 const btns=[...$('#tabs').querySelectorAll('button')],i=btns.indexOf(document.activeElement);if(i<0)return;
 e.preventDefault();let j=i;
 if(e.key==='ArrowLeft')j=(i-1+btns.length)%btns.length;
 if(e.key==='ArrowRight')j=(i+1)%btns.length;
 if(e.key==='Home')j=0;if(e.key==='End')j=btns.length-1;
 btns[j].focus();ui.tab=btns[j].dataset.t;sel.clear();LS.set('ui',ui);render();});
async function gate(){try{const j=await(await fetch('/api/me')).json();csrf=j.csrf||'';$('#gate').hidden=!!j.auth;$('#app').hidden=!j.auth;if(j.auth)render();}catch{$('#err').textContent='Сервер недоступен';}}
$('#lf').onsubmit=async e=>{e.preventDefault();const r=await fetch('/api/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:$('#u').value,pass:$('#p').value})});if(r.ok)gate();else $('#err').textContent=r.status===429?'Слишком много попыток':'Неверный логин или пароль';};
gate();
EOF

cat > public/studio.html <<'EOF'
<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="dark"><meta name="theme-color" content="#141a4d"><meta name="robots" content="noindex,nofollow">
<title>Студия технолога — Хроматека Полесья</title><link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg"><link rel="manifest" href="/manifest.webmanifest">
<link rel="stylesheet" href="/assets/app.css"><link rel="stylesheet" href="/assets/studio.css"></head><body class="studio">
<div class="studio-bg" aria-hidden="true"><i></i><i></i><i></i></div><div class="grain" aria-hidden="true"></div>
<a class="skip" href="#main">К содержанию</a>
<header><span class="brand"><b>ХРОМАТЕКА · СТУДИЯ</b></span><nav aria-label="Навигация студии"><a href="/">На сайт</a><a href="/programs">Программы</a><a href="/calc">Калькулятор</a><a href="/admin">Рецептуры</a><button class="navbtn" data-act="logout">Выйти</button></nav></header>
<main id="main">
<section id="gate" class="panelbox"><h1>Вход в студию</h1><p class="muted">Доступ для сотрудников химической лаборатории</p><form id="lf"><label>Логин<input id="u" autocomplete="username"></label><label>Пароль<input id="p" type="password" autocomplete="current-password"></label><p class="cta"><button class="btn">Войти</button></p><p id="err" class="err" role="alert"></p></form></section>
<div id="app" hidden>
<div class="stabs" id="tabs" role="tablist" aria-label="Разделы студии"></div>
<div class="ctl" id="ctl" role="region" aria-label="Панель управления">
 <div class="c"><span>Поиск</span><input type="search" data-ctl="q" placeholder="партия, тон, химикат…" aria-label="Поиск"></div>
 <div class="c"><span>Аппарат</span><select data-ctl="machine" aria-label="Аппарат"></select></div>
 <div class="c"><span>Статус / категория</span><select data-ctl="status" aria-label="Статус"></select></div>
 <div class="c"><span>Период</span><select data-ctl="period" aria-label="Период"><option value="7">7 дней</option><option value="30">30 дней</option><option value="90">90 дней</option><option value="all">Всё время</option></select></div>
 <div class="c"><span>Сортировка</span><select data-ctl="sort" aria-label="Сортировка"></select></div>
 <div class="c"><span>Плотность</span><div class="row tight"><input type="range" data-ctl="density" min="0" max="2" step="1" aria-label="Плотность строк"><b class="val" data-v="density"></b></div></div>
 <div class="c"><span>Масштаб</span><div class="row tight"><input type="range" data-ctl="scale" min="90" max="125" step="5" aria-label="Масштаб интерфейса"><b class="val" data-v="scale"></b></div></div>
 <div class="c"><span>Цель RFT</span><div class="row tight"><input type="range" data-ctl="target" min="70" max="100" step="1" aria-label="Цель RFT"><b class="val" data-v="target"></b></div></div>
 <div class="c"><span>Акцент</span><input type="color" data-ctl="accent" aria-label="Цвет акцента"></div>
 <div class="c"><span>Фильтры</span><label class="sw"><input type="checkbox" data-ctl="problem">только проблемные</label></div>
 <div class="c"><span>Отклик</span><label class="sw"><input type="checkbox" data-ctl="motion" checked>анимации</label></div>
 <div class="c"><span>Действия</span><div class="row tight"><button class="btn sm ghost" data-act="reset">Сброс</button><button class="btn sm ghost" data-act="randomize">Демо</button><button class="btn sm ghost" data-act="undo">Отменить</button></div></div>
</div>
<section class="spanel" id="p-dash" data-p="dash" role="tabpanel" aria-labelledby="tab-dash"></section>
<section class="spanel" id="p-batches" data-p="batches" role="tabpanel" aria-labelledby="tab-batches"></section>
<section class="spanel" id="p-defects" data-p="defects" role="tabpanel" aria-labelledby="tab-defects"></section>
<section class="spanel" id="p-stock" data-p="stock" role="tabpanel" aria-labelledby="tab-stock"></section>
<section class="spanel" id="p-kpi" data-p="kpi" role="tabpanel" aria-labelledby="tab-kpi"></section>
<section class="spanel" id="p-prog" data-p="prog" role="tabpanel" aria-labelledby="tab-prog"></section>
<section class="spanel" id="p-valid" data-p="valid" role="tabpanel" aria-labelledby="tab-valid"></section>
<section class="spanel" id="p-grad" data-p="grad" role="tabpanel" aria-labelledby="tab-grad"></section>
<section class="spanel" id="p-charts" data-p="charts" role="tabpanel" aria-labelledby="tab-charts"></section>
<section class="spanel" id="p-rec" data-p="rec" role="tabpanel" aria-labelledby="tab-rec"></section>
<section class="spanel" id="p-log" data-p="log" role="tabpanel" aria-labelledby="tab-log"></section>
<section class="spanel" id="p-set" data-p="set" role="tabpanel" aria-labelledby="tab-set"></section>
</div></main>
<footer><p>ОАО «Полесье» · Пинск · Студия технолога · данные хранятся локально в браузере</p></footer>
<div id="scrim"></div><aside id="drawer" role="dialog" aria-modal="true" aria-label="Карточка записи"></aside>
<div id="toast" role="status" aria-live="polite"></div>
<script type="module" src="/assets/studio.js"></script></body></html>
EOF

cat >> public/assets/studio.css <<'EOF'
.row.tight{margin:0;gap:6px}
.navbtn{background:none;border:1px solid var(--line);color:var(--dim);border-radius:8px;padding:6px 10px;font:inherit;font-size:12.5px;cursor:pointer}
.navbtn:hover{color:#fff;border-color:var(--danger)}
table caption{caption-side:top;text-align:left;font-size:12px;color:var(--dim);padding:2px 0 6px}
#drawer :focus-visible,.ctl :focus-visible{outline:2px solid var(--amber);outline-offset:2px}
[aria-selected="true"]{font-weight:600}
EOF

cat > README.md <<'EOF'
# Хроматека Полесья (CHROMATEKA POLESIA)
Цифровая химическая лаборатория ОАО «Полесье», Пинск. Zero-dependency: статические страницы + Vercel Node Serverless + PWA + ИИ-агент + студия технолога (партии, брак, склад, KPI RFT, валидатор программ T858).

## Локально (Termux / любой Linux)
    pkg install nodejs-lts git -y
    node build.mjs && node tools/postbuild.mjs   # генерация страниц
    node tools/check.mjs                          # синтаксис + разметка + CSP-проверка inline-style
    node dev-server.mjs                           # http://localhost:8080 (с Eruda и превью адаптации)
    node server.mjs                               # production-сервер :3000 (без отладочных инъекций)

## Docker
    docker build -t chromateka .
    docker run --rm -p 3000:3000 -e AUTH_SECRET=... -e ADMIN_USER=... -e ADMIN_PASS=... chromateka

## Переменные окружения (Vercel / Docker) — ОБЯЗАТЕЛЬНО
    AUTH_SECRET            случайная строка ≥16 символов (HMAC сессий и CSRF)
    ADMIN_USER             логин администратора
    ADMIN_PASS             пароль администратора (не change-me-now)
    UPSTASH_REDIS_REST_URL / UPSTASH_REDIS_REST_TOKEN   опционально: постоянное хранение рецептур
    AI_API_URL / AI_API_KEY / AI_MODEL                 опционально: внешний LLM для ИИ-агента
Без AUTH_SECRET/ADMIN_PASS в production вход отключается (HTTP 503) — защита от дефолтных учётных данных.

## Деплой
1. git push в github.com/j8036606/chromateka-polesia
2. Vercel → Import repo → Framework Preset: Other → Output Directory: public → добавить env → Deploy
3. CI (.github/workflows/ci.yml) прогоняет check, build и smoke-тест production-сервера на каждый push

## Безопасность
CSP (script/style только 'self'), HSTS preload, COOP/CORP, nosniff, DENY frame, SameSite=Strict + HttpOnly + Secure cookie,
timing-safe сравнение пароля, rate-limit на login/write/agent, CSRF-токен, санитизация ввода, защита CSV-инъекций,
таймауты внешних запросов, /sw.js с no-store (мгновенные обновления service worker).

## Данные студии
Хранятся в localStorage браузера (вкладка «Настройки» → пересоздать демо). Экспорт/импорт JSON и CSV — в соответствующих вкладках.
EOF

node tools/check.mjs
node build.mjs
node tools/postbuild.mjs
echo "=== ЧАСТЬ 2 ГОТОВА: CSP-безопасные стили, a11y, фокус-ловушка, выход, CSV-защита, README/CI/Docker ==="
echo "Перезапуск: pkill -f dev-server.mjs ; node dev-server.mjs ; открыть http://localhost:8080/studio"
