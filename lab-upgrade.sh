set -e
cd ~/chromateka-polesia

cat > public/assets/labdata.js <<'EOF'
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
EOF

cat > public/assets/labcharts.js <<'EOF'
import {norm} from './pdata.js';
const C={start:'#5a6b9e',end:'#5a6b9e',call:'#e8a020',transfer:'#1f6fb2',temp:'#c22f4c',dose:'#b0348c',drain:'#0e9aa7'};
const esc=s=>String(s??'').replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
export function timeline(p){
 let t=20,x=0;const out=[];
 norm(p).forEach(s=>{
  let d=0,kind=s.fn;
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3;d=Math.abs(s.temp-t)/g+(s.hold||0);t=s.temp;}
  else if(s.fn==='dose')d=s.min;
  else if(s.fn==='drain')d=s.min;
  else if(s.fn==='transfer'){d=s.min;t=s.temp;}
  else if(s.fn==='call')d=2;
  else d=0.4;
  out.push({n:s.n,fn:s.fn,label:s.label||s.fn,x0:x,x1:x+d,temp:s.temp});x+=d;});
 return{bars:out,total:x||1};}
export function gantt(p){
 const{bars,total}=timeline(p);const W=760,rh=17,H=bars.length*rh+34,L=54,R=14;
 let g='';
 for(let m=0;m<=total;m+=60)g+='<line x1="'+(L+m/total*(W-L-R))+'" y1="16" x2="'+(L+m/total*(W-L-R))+'" y2="'+(H-16)+'" stroke="#ffffff14"/><text x="'+(L+m/total*(W-L-R))+'" y="'+(H-4)+'" font-size="9" fill="#8f97c9" text-anchor="middle">'+m+'</text>';
 bars.forEach((b,i)=>{const y=18+i*rh,x=L+b.x0/total*(W-L-R),w=Math.max(1.5,(b.x1-b.x0)/total*(W-L-R));
  g+='<text x="'+(L-6)+'" y="'+(y+10)+'" font-size="9" fill="#b9bfe4" text-anchor="end">'+String(b.n).padStart(3,'0')+'</text>'
   +'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="12" rx="3" fill="'+(C[b.fn]||'#5a6b9e')+'"><title>шаг '+b.n+' · '+esc(b.label)+' · '+Math.round(b.x1-b.x0)+' мин</title></rect>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Диаграмма Ганта шагов программы">'+g
 +'<text x="'+L+'" y="10" font-size="9" fill="#8f97c9">минуты от начала · всего ≈'+Math.round(total)+' мин</text></svg>';}
export function compare(a,b){
 const A=timeline(a),B=timeline(b);const total=Math.max(A.total,B.total);
 const W=760,H=200,L=44,R=14,T=16,Bm=30,M=110;
 const sx=v=>L+v/total*(W-L-R),sy=v=>T+(1-v/M)*(H-T-Bm);
 const path=tl=>{let t=20,x=0,d='M'+sx(0)+' '+sy(20);
  norm(tl.p).forEach(s=>{
   if(s.fn==='temp'){const g=s.grad>0?s.grad:3,r=Math.abs(s.temp-t)/g;d+=' L'+sx(x+r)+' '+sy(s.temp);x+=r;d+=' L'+sx(x+(s.hold||0))+' '+sy(s.temp);x+=(s.hold||0);t=s.temp;}
   else if(s.fn==='dose'){d+=' L'+sx(x+s.min)+' '+sy(t);x+=s.min;}
   else if(s.fn==='transfer'){t=s.temp;d+=' L'+sx(x+s.min)+' '+sy(t);x+=s.min;}
   else if(s.fn==='drain'){d+=' L'+sx(x+s.min)+' '+sy(t);x+=s.min;}
   else if(s.fn==='call'){d+=' L'+sx(x+2)+' '+sy(t);x+=2;}});
  return d;};
 let g='';for(let y=0;y<=100;y+=25)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff14"/><text x="'+(L-6)+'" y="'+(sy(y)+4)+'" font-size="9" fill="#8f97c9" text-anchor="end">'+y+'</text>';
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Сравнение температурных профилей">'+g
 +'<path d="'+path({p:a})+'" fill="none" stroke="#0e9aa7" stroke-width="2.6"/>'
 +'<path d="'+path({p:b})+'" fill="none" stroke="#e8a020" stroke-width="2.2" stroke-dasharray="7 5"/>'
 +'<text x="'+(W-R)+'" y="'+(H-6)+'" font-size="9" fill="#8f97c9" text-anchor="end">мин · сплошная — '+esc(a.name.slice(0,22))+' · пунктир — '+esc(b.name.slice(0,22))+'</text></svg>';}
export const GANTT_LEGEND=[['temp','Регулятор','#c22f4c'],['dose','Дозирование','#b0348c'],['call','Вызов','#e8a020'],['transfer','Перекачка','#1f6fb2'],['drain','Слив','#0e9aa7']];
EOF

cat > public/assets/editor.js <<'EOF'
import {norm,CHEM} from './pdata.js';
import {validate,autofix} from './validate.js';
import {gantt,compare,timeline,GANTT_LEGEND} from './labcharts.js';
import {profileSVG,barsSVG,phases,resources} from './charts.js';
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const VKEY='chroma.versions.v1';
export const TYPES={S:'Старт',E:'Конец',C:'Вызов оператора',X:'Перекачка ПБ→машина',T:'Регулятор температур',D:'Дозирование',R:'Слив'};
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
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/studio.js';
let s=fs.readFileSync(f,'utf8');
s=s.replace("import * as OPS from './ops.js';",
"import * as OPS from './ops.js';\nimport * as LAB from './labdata.js';\nimport * as ED from './editor.js';");
s=s.replace("const TABS=[['dash','Обзор'],['batches','Журнал партий'],['defects','Брак / перекрасы'],['stock','Склад'],['kpi','KPI RFT'],['prog','Программы'],['valid','Валидатор'],['grad','Градиенты'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал проверок'],['set','Настройки']];",
"const TABS=[['dash','Обзор'],['batches','Журнал партий'],['defects','Брак / перекрасы'],['stock','Склад'],['kpi','KPI RFT'],['cat','Каталоги'],['notes','Заметки'],['edit','Редактор'],['prog','Программы'],['valid','Валидатор'],['grad','Калькулятор'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал проверок'],['set','Настройки']];");
s=s.replace("let cur=0,csrf='',dragId=null,lastFocus=null,tabSig='',queued=false,searchTimer=0;",
"let cur=0,csrf='',dragId=null,lastFocus=null,tabSig='',queued=false,searchTimer=0;\nlet catKind='dyes',catSort='name',noteTag='',cmpIdx=1;\nconst calc=Object.assign({tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},LS.get('calc',{}));");
s=s.replace("const ctx={ui,sel,cfg};",
"const ctx={ui,sel,cfg,store,catKind,catSort,noteTag,cmpIdx,calc,prog:P,findings:F,selector:selProg};");
s=s.replace("  else if(ui.tab==='kpi'){ctx.rows=OPS.filterRows('batches',ui);el.innerHTML=OPS.renderKPI(ctx);}",
"  else if(ui.tab==='kpi'){ctx.rows=OPS.filterRows('batches',ui);el.innerHTML=OPS.renderKPI(ctx);}\n  else if(ui.tab==='cat')el.innerHTML=LAB.renderCatalogs(ctx);\n  else if(ui.tab==='notes')el.innerHTML=LAB.renderNotes(ctx);\n  else if(ui.tab==='edit')el.innerHTML=ED.renderEditor(ctx);\n  else if(ui.tab==='grad'){el.innerHTML=ED.renderCalc(ctx);const o=el.querySelector('#cxout');if(o)o.innerHTML=ED.calcOut(calc);}\n  else if(ui.tab==='charts')el.innerHTML=ED.renderGraphs(ctx);");
s=s.replace(" if(ui.tab==='grad'){el.innerHTML='<h1>Калькулятор градиентов</h1>"," if(false){el.innerHTML='<h1>Калькулятор градиентов</h1>");
s=s.replace(" if(ui.tab==='charts'){el.innerHTML='<h1>Графики программы</h1>"," if(false){el.innerHTML='<h1>Графики программы</h1>");
s=s.replace(" const a=t.dataset.act,p=a.split(':');",
` const a=t.dataset.act,p=a.split(':');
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
  const P0=P();
  if(p[1]==='edit'){openDrawer(ED.stepForm(P0,+p[2]));return;}
  if(p[1]==='up'||p[1]==='down'||p[1]==='del'||p[1]==='dup'){ED.op(P0,p[1],+p[2]);LS.set('progs',store);schedule();toast('Шаг изменён',true);return;}
  if(p[1]==='add'){ED.op(P0,'add',+p[2],p[3]);LS.set('progs',store);schedule();toast('Шаг добавлен',true);return;}
  if(p[1]==='fix'){const f=F()[+p[2]];if(f&&f.fix){f.fix(P0);ED.renumber(P0);LS.set('progs',store);schedule();toast('Исправлено: '+f.code,true);}return;}
  if(p[1]==='fixall'){const n=autofix(P0,F(),cfg);ED.renumber(P0);LS.set('progs',store);schedule();toast('Автоисправлений: '+n,true);return;}
  if(p[1]==='ver'){ED.saveVersion(P0.id,P0,'ручное сохранение');schedule();toast('Версия сохранена');return;}
  if(p[1]==='restore'){const v=ED.versions(P0.id)[+p[2]];if(v){store[cur]=JSON.parse(v.json);LS.set('progs',store);schedule();toast('Версия восстановлена',true);}return;}
  if(p[1]==='verdel'){ED.delVersion(P0.id,+p[2]);schedule();return;}
  if(p[1]==='exp'){download(P0.id+'.json',JSON.stringify(P0,null,2),'application/json');return;}
  if(p[1]==='reset'){const o=PROGRAMS.find(x=>x.id===P0.id);if(o){store[cur]=JSON.parse(JSON.stringify(o));LS.set('progs',store);schedule();toast('Возвращена исходная версия',true);}return;}
  if(p[1]==='imp'){try{const o=JSON.parse(document.getElementById('edimp').value);if(!o||!Array.isArray(o.steps))throw 0;store[cur]=o;LS.set('progs',store);schedule();toast('Программа импортирована');}catch{toast('Некорректный JSON');}return;}
  return;}
 if(p[0]==='cx'){
  if(p[1]==='preset'){const d=ED.CALC_DOSE[calc.tone];Object.assign(calc,d);LS.set('calc',calc);schedule();toast('Нормы тона подставлены');return;}
  if(p[1]==='csv'){download('raschet.csv',ED.calcCsv(calc),'text/csv;charset=utf-8');toast('Расчёт выгружен');return;}
  return;}`);
s=s.replace(" if(s&&s.dataset.act==='progsel'){cur=+s.value;schedule();return;}",
" if(s&&s.dataset.act==='progsel'){cur=+s.value;schedule();return;}\n if(s&&s.dataset.act==='cat:sort'){catSort=s.value;schedule();return;}\n if(s&&s.dataset.act==='ed:cmp'){cmpIdx=+s.value;schedule();return;}\n if(s&&s.dataset.c){const k=s.dataset.c;calc[k]=k==='tone'?s.value:(parseFloat(s.value)||0);LS.set('calc',calc);const o=document.querySelector('#cxout');if(o)o.innerHTML=ED.calcOut(calc);return;}");
s=s.replace("document.addEventListener('input',e=>{\n const c=e.target.closest('[data-ctl]');if(!c)return;",
"document.addEventListener('input',e=>{\n const cx=e.target.closest('[data-c]');\n if(cx&&cx.type!=='checkbox'&&cx.tagName!=='SELECT'){const k=cx.dataset.c;calc[k]=k==='tone'?cx.value:(parseFloat(cx.value)||0);LS.set('calc',calc);const o=document.querySelector('#cxout');if(o){o.innerHTML=ED.calcOut(calc);applyStyles(o);}return;}\n const c=e.target.closest('[data-ctl]');if(!c)return;");
s=s.replace(" if(f.id==='dform'){",
` if(f.id==='catform'){e.preventDefault();const d={};f.querySelectorAll('[data-f]').forEach(i=>d[i.dataset.f]=i.type==='number'?(parseFloat(i.value)||0):i.value);LAB.saveItem(f.dataset.kind,f.dataset.id,d);closeDrawer();schedule();toast('Каталог сохранён',true);return;}
 if(f.id==='noteform'){e.preventDefault();const g=k=>f.querySelector('[data-f='+k+']');
  LAB.saveNote(f.dataset.id,{title:g('title').value.trim()||'Без названия',body:g('body').value,tags:g('tags').value.split(',').map(x=>x.trim()).filter(Boolean).slice(0,8),pinned:g('pinned').checked});
  closeDrawer();schedule();toast('Заметка сохранена',true);return;}
 if(f.id==='stepform'){e.preventDefault();const d={};f.querySelectorAll('[data-f]').forEach(i=>d[i.dataset.f]=i.value);ED.applyStep(P(),+f.dataset.i,d);LS.set('progs',store);closeDrawer();schedule();toast('Шаг обновлён',true);return;}
 if(f.id==='dform'){`);
s=s.replace("  if(canUndo()){e.preventDefault();const l=undo();toast(l?'Отменено: '+l:'Нечего отменять');schedule();}return;}",
"  const l=LAB.undoLab()||undo();if(l){e.preventDefault();toast('Отменено: '+l);schedule();}return;}");
fs.writeFileSync(f,s);
console.log('OK   studio.js: каталоги, заметки, редактор, калькулятор, графики подключены');
NODEEOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/studio.html';
let s=fs.readFileSync(f,'utf8');
const add=['cat','notes','edit'].map(k=>'<section class="spanel" id="p-'+k+'" data-p="'+k+'" role="tabpanel" aria-labelledby="tab-'+k+'"></section>').join('\n');
s=s.replace('<section class="spanel" id="p-prog"',add+'\n<section class="spanel" id="p-prog"');
fs.writeFileSync(f,s);
console.log('OK   studio.html: добавлены панели каталогов, заметок и редактора');
NODEEOF

cat >> public/assets/studio.css <<'EOF'
.cnt{background:#ffffff14;border-radius:10px;padding:0 7px;font-size:11px;margin-left:4px}
.chip.on{color:#fff;border-color:var(--turq);background:#0e9aa71f}
.chip.sm{font-size:11px;padding:2px 8px}
.nt-grid{display:grid;gap:14px;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));margin:14px 0}
.nt-card{background:linear-gradient(155deg,var(--surface),#161d4d);border:1px solid var(--line);border-left:3px solid var(--line);border-radius:14px;padding:14px;transition:transform .18s,border-color .18s}
.nt-card:hover{transform:translateY(-2px);border-color:var(--turq)}
.nt-card.pin{border-left-color:var(--amber)}
.nt-head{display:flex;align-items:flex-start;gap:8px;justify-content:space-between;margin-bottom:8px}
.nt-head b{color:#fff;font-size:15px;font-family:var(--font-display);letter-spacing:.02em}
.nt-view{font-size:13.5px;color:var(--txt);line-height:1.6}
.nt-view h2{font-size:16px;margin:10px 0 6px;border:0;padding:0}
.nt-view h2::after{display:none}
.nt-view h3{font-size:14.5px;margin:10px 0 5px}
.nt-view h4{font-size:13.5px;color:var(--amber);margin:8px 0 4px}
.nt-view p{margin:6px 0}
.nt-view code{font-family:var(--font-mono);background:#0d1233;border:1px solid var(--line);border-radius:4px;padding:1px 5px;font-size:12px}
.nt-view blockquote{border-left:3px solid var(--turq);margin:8px 0;padding:4px 0 4px 12px;color:var(--dim)}
.nt-view hr{border:0;border-top:1px solid var(--line);margin:10px 0}
.nt-foot{display:flex;flex-wrap:wrap;gap:6px;align-items:center;margin-top:10px;padding-top:8px;border-top:1px solid var(--line-soft)}
.nt-area{min-height:260px;font-family:var(--font-mono);font-size:13px;line-height:1.55}
.ed-t td{vertical-align:middle}
.ed-acts{white-space:nowrap;display:flex;gap:4px;flex-wrap:wrap}
.ed-acts .icon{width:28px;height:28px;font-size:12px}
.cx{max-width:none}
#cxout .kpi b{font-variant-numeric:tabular-nums}
.finding .mtool{margin-top:8px}
EOF

cat >> public/assets/app.css <<'EOF'
:root{--font-serif:"Noto Serif",Georgia,"Times New Roman",serif}
.lead{font-family:var(--font-serif);font-size:17.5px;line-height:1.7;letter-spacing:.002em}
h1{letter-spacing:-.012em}
h2{letter-spacing:.004em}
.brand b{letter-spacing:.18em}
table b,td b,.kpi b,.stats b{font-variant-numeric:tabular-nums lining-nums}
blockquote{font-family:var(--font-serif);font-style:italic}
@media(max-width:860px){.lead{font-size:16.5px}}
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
for(const id of ['p-cat','p-notes','p-edit','p-grad','p-charts','p-batches','p-kpi']){
 const ok=html.includes('id="'+id+'"');if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+'панель '+id);}
for(const f of ['/assets/labdata.js','/assets/editor.js','/assets/labcharts.js','/assets/studio.js']){
 const r=await fetch(base+f);const ok=r.status===200;if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+f+' '+r.status);}
const mods=await import('./public/assets/labdata.js').catch(e=>null);
console.log(mods?'OK   labdata импортируется':'FAIL labdata');
const ed=await import('./public/assets/editor.js').catch(e=>({err:e.message}));
if(ed.err){bad++;console.log('FAIL editor: '+ed.err);}else console.log('OK   editor импортируется');
const pd=await import('./public/assets/pdata.js');
const va=await import('./public/assets/validate.js');
for(const p of pd.PROGRAMS){
 const f=va.validate(p,va.DEFAULTS);
 console.log('     '+p.id+': '+f.length+' замечаний ('+f.filter(x=>x.sev==='error').length+' критичных)');
 if(p.id==='p9'&&f.length){bad++;console.log('FAIL пр.9 должна быть чистой');}
}
const c=ed.calcOut?ed.calcOut({tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96}):'';
const okc=c.includes('64')&&c.includes('1 : 8.0');if(!okc)bad++;
console.log((okc?'OK   ':'FAIL ')+'калькулятор: соль 64 кг, модуль 1:8');
console.log(bad?'\nОШИБОК: '+bad:'\nВСЁ РАБОТАЕТ: каталоги, заметки, редактор, калькулятор, графики');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ГОТОВО: каталоги + заметки + редактор программ + калькулятор + графики ==="
echo "Запуск: node dev-server.mjs   →   http://localhost:8080/studio"
