const KEY='chroma.lab.v1';
export const KINDS={dyes:'Красители',chems:'Химикаты',equip:'Оборудование',shades:'Оттенки'};
const S=v=>String(v??'').replace(new RegExp('[\\u0000-\\u001F\\u007F]','g'),'').slice(0,400);
const N=(v,d)=>{const n=Number(v);return Number.isFinite(n)?n:d;};
export const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
export const SCHEMA={
 dyes:[['name','Наименование','text'],['brand','Бренд','text'],['type','Тип','sel:VS|MCT|Бифункциональный'],['tone','Тон','sel:light|medium|dark|black'],['strength','Сила, %','num'],['price','Цена, BYN/кг','num'],['stock','Остаток, кг','num'],['supplier','Поставщик','text'],['note','Примечание','area']],
 chems:[['name','Наименование','text'],['group','Группа','sel:Электролит|Щёлочь|Кислота|ПАВ|Прочее'],['conc','Концентрация','text'],['dose','Рабочая доза, г/л','text'],['price','Цена, BYN/кг','num'],['supplier','Поставщик','text'],['hazard','Опасность','text'],['note','Примечание','area']],
 equip:[['name','Аппарат','text'],['vendor','Изготовитель','text'],['ctrl','Контроллер','text'],['vol','Объём ванны, л','num'],['maxT','Макс. t, °C','num'],['maxP','Макс. P, бар','num'],['year','Год','num'],['status','Состояние','sel:В работе|Резерв|Ремонт'],['note','Примечание','area']],
 shades:[['code','Код оттенка','text'],['name','Название','text'],['tone','Тон','sel:light|medium|dark|black'],['program','Программа','sel:6|10|12|9|14'],['dE','ΔE к эталону','num'],['lab','Lab L*a*b*','text'],['date','Дата утверждения','date'],['note','Примечание','area']]
};
const TONE={light:'Светлый',medium:'Средний',dark:'Тёмный',black:'Чёрный'};
export const toneName=t=>TONE[t]||t;
function seed(){return{
 dyes:[
  {id:'D1',name:'Индиго 214',brand:'Bellini Chem',type:'Бифункциональный',tone:'medium',strength:100,price:96,stock:18.4,supplier:'Bellini Chem',note:'Основной синий. Хорошая совместимость в трихромии.'},
  {id:'D2',name:'Мадер 322',brand:'Bellini Chem',type:'VS',tone:'dark',strength:100,price:104,stock:6.2,supplier:'Bellini Chem',note:'Ниже минимума склада — заказать.'},
  {id:'D3',name:'Янтарь 041',brand:'Bellini Chem',type:'MCT',tone:'light',strength:100,price:88.5,stock:12.8,supplier:'Bellini Chem',note:'Тёплый жёлтый, светостойкость высокая.'},
  {id:'D4',name:'Чёрный 999',brand:'Bellini Chem',type:'Бифункциональный',tone:'black',strength:100,price:72,stock:44,supplier:'Bellini Chem',note:'Для >6 %: двойная мыловка обязательна.'},
  {id:'D5',name:'Бирюза 108',brand:'Reactive Blue 21',type:'VS',tone:'medium',strength:100,price:132,stock:9.5,supplier:'Реахим-Минск',note:'Фталоцианин: секвестрант обязателен, миграция 20–30 мин.'}],
 chems:[
  {id:'C1',name:'Соль NaCl',group:'Электролит',conc:'техническая',dose:'10–100',price:0.42,supplier:'Солигорск-Хим',hazard:'—',note:'Глауберова соль — дозу ×2.'},
  {id:'C2',name:'Сода кальцинированная',group:'Щёлочь',conc:'99 %',dose:'5–25',price:1.15,supplier:'Химпром-Гродно',hazard:'Раздражающее',note:'Только свежая вода под раствор.'},
  {id:'C3',name:'Каустик',group:'Щёлочь',conc:'50 %',dose:'1–4 (100 %)',price:2.3,supplier:'Химпром-Гродно',hazard:'Едкое',note:'Навеска 50 % раствора ×2.'},
  {id:'C4',name:'Уксусная кислота',group:'Кислота',conc:'80 %',dose:'0,5–1,5',price:2.85,supplier:'Реахим-Минск',hazard:'Едкое',note:'Нейтрализация до pH 6,5–7,0.'},
  {id:'C5',name:'Мыловочный агент',group:'ПАВ',conc:'жидкий',dose:'1–3',price:7.25,supplier:'Bellini Chem',hazard:'—',note:'Работает при 95–98 °C.'},
  {id:'C6',name:'Секвестрант',group:'Прочее',conc:'жидкий',dose:'0,5–2',price:8.6,supplier:'Bellini Chem',hazard:'—',note:'Обязателен при жёсткой воде и для бирюзы.'},
  {id:'C7',name:'Мягчитель катионный',group:'ПАВ',conc:'эмульсия',dose:'2–4',price:9.4,supplier:'OBEM SpA',hazard:'—',note:'Только свежая вода, pH 5–6, 40 °C, последним.'}],
 equip:[
  {id:'E1',name:'Эко-блок 1350',vendor:'Thies',ctrl:'T858',vol:1600,maxT:140,maxP:3.5,year:2014,status:'В работе',note:'5 рядов, пряжа в бобинах.'},
  {id:'E2',name:'Thies TRD',vendor:'Thies',ctrl:'Setex 737 XL',vol:4200,maxT:140,maxP:3.5,year:2009,status:'В работе',note:'Струйный, ткань, 3–6 канатов.'},
  {id:'E3',name:'Bellini Leonardo 680',vendor:'Loris Bellini / OBEM SpA',ctrl:'Leonardo',vol:2400,maxT:140,maxP:4,year:2016,status:'В работе',note:'APP/ITEM API/CA/1750/1500; IN11820.'},
  {id:'E4',name:'STALAM RF',vendor:'STALAM',ctrl:'—',vol:0,maxT:110,maxP:0,year:2018,status:'В работе',note:'RF 27,12 МГц, сушка бобин.'}],
 shades:[
  {id:'S1',code:'214',name:'Индиго',tone:'medium',program:'10',dE:0.62,lab:'32.1 / 8.4 / -41.2',date:'2026-11-14',note:'Эталон утверждён колористом.'},
  {id:'S2',code:'108',name:'Бирюза',tone:'medium',program:'9',dE:0.79,lab:'61.8 / -32.5 / -12.1',date:'2026-12-04',note:'Секвестрант 1,5 г/л.'},
  {id:'S3',code:'900',name:'Графит',tone:'dark',program:'12',dE:0.66,lab:'28.4 / 1.2 / -3.8',date:'2026-11-20',note:''},
  {id:'S4',code:'999',name:'Чёрный',tone:'black',program:'9',dE:0.88,lab:'18.2 / 0.4 / -1.1',date:'2026-11-25',note:'Двойная мыловка 98 °C.'},
  {id:'S5',code:'021',name:'Пудра',tone:'light',program:'6',dE:0.35,lab:'88.6 / 2.1 / 6.4',date:'2026-12-02',note:''}],
 notes:[
  {id:'N1',title:'Правило свежей воды под щёлочь',body:'# Главное\nСоду и каустик растворять **только в свежей воде**.\n\n- иначе гидролиз красителя в баке\n- осадок и пятна на пряже\n- потеря тона\n\n> Проверено на партиях П-2611-006 и П-2611-015.',tags:['щёлочь','дефекты'],pinned:true,created:'2026-11-06',updated:'2026-12-01'},
  {id:'N2',title:'Бирюза: чек-лист перед пуском',body:'## Перед крашением\n- секвестрант `1,5 г/л` в ванну\n- краситель растворить при 60 °C с перемешиванием\n- электролит вводить порционно\n\n## Режим\nДозирование 40 мин, миграция 20–30 мин, каустик осторожно.\n\nОтмывка **двойная**.',tags:['бирюза','пр.9'],pinned:true,created:'2026-11-28',updated:'2026-12-04'},
  {id:'N3',title:'Мыловка и устойчивость',body:'При 60 °C гидролизат остаётся в волокне: ΔE может совпадать, а ISO 105-C06 провалится.\n\nНорма: **95–98 °C, 15–20 мин**, для >6 % — два цикла.',tags:['мыловка','ISO'],pinned:false,created:'2026-11-12',updated:'2026-11-12'},
  {id:'N4',title:'Смена программы на T858',body:'1. Проверить нумерацию шагов\n2. Убедиться, что дозирование линейное (градиент 0)\n3. Насос СТОП на сливах\n4. Полные сливы перед нейтрализацией и выгрузкой\n\n---\nПрогнать водный тест без химикатов.',tags:['T858','валидатор'],pinned:false,created:'2026-10-30',updated:'2026-11-18'}]
};}
function sanitize(r){const s=r&&typeof r==='object'?r:{};const out={};
 Object.keys(KINDS).forEach(k=>{out[k]=(Array.isArray(s[k])?s[k]:[]).slice(0,500).map((x,i)=>{const o={id:S(x.id)||k+i};
  SCHEMA[k].forEach(f=>{o[f[0]]=f[2]==='num'?N(x[f[0]],0):S(x[f[0]]);});return o;});});
 out.notes=(Array.isArray(s.notes)?s.notes:[]).slice(0,500).map((x,i)=>({id:S(x.id)||'N'+i,title:S(x.title)||'Без названия',
  body:String(x.body??'').slice(0,20000),tags:(Array.isArray(x.tags)?x.tags:[]).slice(0,8).map(t=>S(t).slice(0,20)),
  pinned:!!x.pinned,created:S(x.created)||new Date().toISOString().slice(0,10),updated:S(x.updated)||new Date().toISOString().slice(0,10)}));
 return out;}
function load(){let v=null;try{v=JSON.parse(localStorage.getItem(KEY));}catch{}
 const s=sanitize(v&&v.dyes?v:seed());try{localStorage.setItem(KEY,JSON.stringify(s))}catch{}return s;}
export const LAB=load();
export function saveLab(){try{localStorage.setItem(KEY,JSON.stringify(LAB))}catch{}}
export function reseedLab(){Object.assign(LAB,seed());saveLab();}
const st=[];
export function snapLab(l){st.push({l,j:JSON.stringify(LAB)});if(st.length>25)st.shift();}
export function undoLab(){const s=st.pop();if(!s)return null;Object.assign(LAB,sanitize(JSON.parse(s.j)));saveLab();return s.l;}
export const lid=p=>p+Date.now().toString(36).slice(-5).toUpperCase();
export function rows(kind,q,sort){
 let r=LAB[kind].slice();
 if(q){const s=q.toLowerCase();r=r.filter(x=>Object.values(x).join(' ').toLowerCase().includes(s));}
 if(sort==='name')r.sort((a,b)=>String(a.name||a.title||'').localeCompare(String(b.name||b.title||''),'ru'));
 else if(sort==='price')r.sort((a,b)=>(b.price||0)-(a.price||0));
 else if(sort==='stock')r.sort((a,b)=>(a.stock||0)-(b.stock||0));
 return r;}
export function noteRows(q,tag){
 let r=LAB.notes.slice().sort((a,b)=>(b.pinned?1:0)-(a.pinned?1:0)||String(b.updated).localeCompare(String(a.updated)));
 if(tag)r=r.filter(n=>n.tags.includes(tag));
 if(q){const s=q.toLowerCase();r=r.filter(n=>(n.title+' '+n.body+' '+n.tags.join(' ')).toLowerCase().includes(s));}
 return r;}
export const allTags=()=>[...new Set(LAB.notes.flatMap(n=>n.tags))].sort();
export function saveItem(kind,id,data){
 const arr=LAB[kind];
 if(id){const r=arr.find(x=>x.id===id);if(!r)return;snapLab('изменение '+id);Object.assign(r,data);}
 else{snapLab('создание в '+KINDS[kind]);const o=Object.assign({id:lid(kind[0].toUpperCase())},data);arr.unshift(o);}
 saveLab();}
export function delItem(kind,id){snapLab('удаление '+id);LAB[kind]=LAB[kind].filter(x=>x.id!==id);saveLab();}
export function saveNote(id,data){
 const now=new Date().toISOString().slice(0,10);
 if(id){const n=LAB.notes.find(x=>x.id===id);if(!n)return;snapLab('правка заметки');Object.assign(n,data,{updated:now});}
 else{snapLab('новая заметка');LAB.notes.unshift(Object.assign({id:lid('N'),created:now,updated:now,pinned:false,tags:[]},data));}
 saveLab();}
export function delNote(id){snapLab('удаление заметки');LAB.notes=LAB.notes.filter(x=>x.id!==id);saveLab();}
export function pinNote(id){const n=LAB.notes.find(x=>x.id===id);if(n){snapLab('закрепление');n.pinned=!n.pinned;saveLab();}}
export function md(src){
 const lines=esc(src).split('\n');const out=[];let list=false;
 const inl=t=>t.replace(/\*\*([^*]+)\*\*/g,'<strong>$1</strong>').replace(/`([^`]+)`/g,'<code>$1</code>');
 for(const raw of lines){
  const l=raw.trimEnd();
  if(/^###\s+/.test(l)){if(list){out.push('</ul>');list=false;}out.push('<h4>'+inl(l.slice(4))+'</h4>');continue;}
  if(/^##\s+/.test(l)){if(list){out.push('</ul>');list=false;}out.push('<h3>'+inl(l.slice(3))+'</h3>');continue;}
  if(/^#\s+/.test(l)){if(list){out.push('</ul>');list=false;}out.push('<h2>'+inl(l.slice(2))+'</h2>');continue;}
  if(/^---+$/.test(l)){if(list){out.push('</ul>');list=false;}out.push('<hr>');continue;}
  if(/^&gt;\s?/.test(l)){if(list){out.push('</ul>');list=false;}out.push('<blockquote>'+inl(l.replace(/^&gt;\s?/,''))+'</blockquote>');continue;}
  if(/^[-*]\s+/.test(l)){if(!list){out.push('<ul class="rules">');list=true;}out.push('<li>'+inl(l.slice(2))+'</li>');continue;}
  if(/^\d+\.\s+/.test(l)){if(!list){out.push('<ul class="rules">');list=true;}out.push('<li>'+inl(l.replace(/^\d+\.\s+/,''))+'</li>');continue;}
  if(!l){if(list){out.push('</ul>');list=false;}continue;}
  if(list){out.push('</ul>');list=false;}
  out.push('<p>'+inl(l)+'</p>');
 }
 if(list)out.push('</ul>');
 return out.join('');}
function field(f,val){
 const[k,label,t]=f,id='lb-'+k;
 if(t==='area')return '<label for="'+id+'">'+esc(label)+'<textarea id="'+id+'" data-f="'+k+'">'+esc(val)+'</textarea></label>';
 if(t.startsWith('sel:')){const opts=t.slice(4).split('|');
  return '<label for="'+id+'">'+esc(label)+'<select id="'+id+'" data-f="'+k+'">'+opts.map(o=>'<option value="'+esc(o)+'"'+(String(val)===o?' selected':'')+'>'+esc(t==='sel:light|medium|dark|black'?toneName(o):o)+'</option>').join('')+'</select></label>';}
 return '<label for="'+id+'">'+esc(label)+'<input id="'+id+'" data-f="'+k+'" type="'+(t==='num'?'number':t==='date'?'date':'text')+'"'+(t==='num'?' step="0.01"':'')+' value="'+esc(val)+'"></label>';}
export function itemForm(kind,id){
 const r=id?LAB[kind].find(x=>x.id===id):null;
 return '<div class="dhead"><h2>'+esc(KINDS[kind])+(r?' · '+esc(r.name||r.code||r.id):' · новая запись')+'</h2><button class="icon" data-act="drawer:close" aria-label="Закрыть">✕</button></div>'
 +'<form id="catform" data-kind="'+kind+'" data-id="'+esc(id||'')+'"><div class="grid2">'+SCHEMA[kind].map(f=>field(f,r?r[f[0]]:'')).join('')+'</div>'
 +'<p class="cta"><button class="btn" type="submit">Сохранить</button>'+(r?'<button class="btn danger" type="button" data-act="cat:del:'+kind+':'+esc(r.id)+'">Удалить</button>':'')+'<button class="btn ghost" type="button" data-act="drawer:close">Отмена</button></p></form>';}
export function noteForm(id){
 const n=id?LAB.notes.find(x=>x.id===id):null;
 return '<div class="dhead"><h2>'+(n?'Заметка · '+esc(n.title):'Новая заметка')+'</h2><button class="icon" data-act="drawer:close" aria-label="Закрыть">✕</button></div>'
 +'<form id="noteform" data-id="'+esc(id||'')+'">'
 +'<label for="nt-t">Заголовок<input id="nt-t" data-f="title" value="'+esc(n?n.title:'')+'" required></label>'
 +'<label for="nt-g">Теги через запятую<input id="nt-g" data-f="tags" value="'+esc(n?n.tags.join(', '):'')+'"></label>'
 +'<label for="nt-b">Текст (поддерживается # заголовок, - список, **жирный**, `код`, &gt; цитата)<textarea id="nt-b" data-f="body" class="nt-area">'+esc(n?n.body:'')+'</textarea></label>'
 +'<label class="sw"><input type="checkbox" data-f="pinned"'+(n&&n.pinned?' checked':'')+'>закрепить сверху</label>'
 +'<p class="cta"><button class="btn" type="submit">Сохранить</button>'+(n?'<button class="btn danger" type="button" data-act="note:del:'+esc(n.id)+'">Удалить</button>':'')+'<button class="btn ghost" type="button" data-act="drawer:close">Отмена</button></p></form>'
 +(n?'<h3>Предпросмотр</h3><div class="nt-view">'+md(n.body)+'</div>':'');}
export function renderCatalogs(ctx){
 const kind=ctx.catKind||'dyes',q=ctx.ui.q||'',r=rows(kind,q,ctx.catSort||'name');
 const cols=SCHEMA[kind].filter(f=>f[2]!=='area').slice(0,7);
 return '<h1>Каталоги лаборатории</h1>'
 +'<div class="row tight">'+Object.entries(KINDS).map(([k,t])=>'<button class="btn sm '+(k===kind?'':'ghost')+'" data-act="cat:kind:'+k+'">'+esc(t)+' <span class="cnt">'+LAB[k].length+'</span></button>').join('')+'</div>'
 +'<div class="row"><button class="btn" data-act="cat:new:'+kind+'">+ Запись</button><button class="btn ghost" data-act="cat:export:'+kind+'">Экспорт CSV</button>'
 +'<label class="sr-only" for="catsort">Сортировка</label><select id="catsort" data-act="cat:sort"><option value="name"'+(ctx.catSort==='name'?' selected':'')+'>По названию</option><option value="price"'+(ctx.catSort==='price'?' selected':'')+'>По цене</option><option value="stock"'+(ctx.catSort==='stock'?' selected':'')+'>По остатку</option></select>'
 +'<span class="muted">Поиск сверху фильтрует каталог. Найдено: '+r.length+'</span></div>'
 +'<div class="tablewrap"><table class="wide grid-t"><caption>'+esc(KINDS[kind])+' · '+r.length+' записей</caption><thead><tr>'
 +cols.map(f=>'<th scope="col">'+esc(f[1])+'</th>').join('')+'<th scope="col"></th></tr></thead><tbody>'
 +(r.map(x=>'<tr>'+cols.map(f=>{let v=x[f[0]];if(f[0]==='tone')v=toneName(v);
   return '<td>'+(f[0]==='name'?'<button class="link" data-act="cat:open:'+kind+':'+esc(x.id)+'">'+esc(v)+'</button>':esc(v))+'</td>';}).join('')
  +'<td><button class="btn sm ghost" data-act="cat:open:'+kind+':'+esc(x.id)+'">✎</button></td></tr>').join('')
  ||'<tr><td colspan="'+(cols.length+1)+'" class="empty">Ничего не найдено</td></tr>')
 +'</tbody></table></div>';}
export function renderNotes(ctx){
 const q=ctx.ui.q||'',tag=ctx.noteTag||'',r=noteRows(q,tag),tags=allTags();
 return '<h1>Заметки технолога</h1>'
 +'<div class="row"><button class="btn" data-act="note:new">+ Заметка</button><button class="btn ghost" data-act="note:export">Экспорт JSON</button><span class="muted">Найдено: '+r.length+' из '+LAB.notes.length+'</span></div>'
 +'<div class="views"><span class="vlabel">Теги:</span><button class="chip'+(!tag?' on':'')+'" data-act="note:tag:">все</button>'
 +tags.map(t=>'<button class="chip'+(tag===t?' on':'')+'" data-act="note:tag:'+esc(t)+'">'+esc(t)+'</button>').join('')+'</div>'
 +'<div class="nt-grid">'+(r.map(n=>'<article class="nt-card'+(n.pinned?' pin':'')+'">'
  +'<div class="nt-head"><button class="link" data-act="note:open:'+esc(n.id)+'"><b>'+esc(n.title)+'</b></button>'
  +'<button class="icon" data-act="note:pin:'+esc(n.id)+'" aria-label="Закрепить" title="'+(n.pinned?'Открепить':'Закрепить')+'">'+(n.pinned?'★':'☆')+'</button></div>'
  +'<div class="nt-view">'+md(n.body.slice(0,600))+(n.body.length>600?'<p class="muted">…</p>':'')+'</div>'
  +'<div class="nt-foot">'+n.tags.map(t=>'<span class="chip sm">'+esc(t)+'</span>').join('')+'<span class="muted">'+esc(n.updated)+'</span></div>'
  +'</article>').join('')||'<p class="empty">Заметок нет — создайте первую.</p>')+'</div>';}
export function csvLab(kind){
 const cols=SCHEMA[kind].map(f=>f[0]);
 const cell=v=>{const s=String(v??'').replace(/;/g,',');return /^[=+\-@\t\r]/.test(s)?"'"+s:s;};
 return '\ufeff'+cols.join(';')+'\n'+LAB[kind].map(r=>cols.map(c=>cell(r[c])).join(';')).join('\n');}
