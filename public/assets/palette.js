const ICON='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M16.5 16.5 21 21"/></svg>';
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const KIND={'Раздел':'','Программа':'k-prog','Шаг':'k-step','Статья':'k-art','Термин':'k-term','Аппарат':'k-app','Дефект':'k-def','Химикат':'k-chem','Тон':'k-prog','Контроль':'k-art','Студия':'k-studio'};
let idx=null,items=[],sel=0,loading=false;
const dlg=document.createElement('dialog');dlg.id='palette';dlg.setAttribute('aria-label','Поиск по сайту');
dlg.innerHTML='<div class="pl-box"><div class="pl-top">'+ICON+'<input id="plq" type="search" placeholder="Поиск: программа, шаг, дефект, химикат, термин…" autocomplete="off" aria-label="Строка поиска"><button class="pl-esc" type="button" id="plclose">ESC</button></div>'
 +'<div class="pl-list" id="pllist" role="listbox" aria-label="Результаты"></div>'
 +'<div class="pl-foot"><span><b>↑↓</b> выбор</span><span><b>Enter</b> открыть</span><span><b>Esc</b> закрыть</span><span><b>Ctrl+K</b> вызов</span><span id="plcount"></span></div></div>';
document.body.appendChild(dlg);
const q=dlg.querySelector('#plq'),list=dlg.querySelector('#pllist'),count=dlg.querySelector('#plcount');
const SUG=['программа 9','дозирование','мыловка','бирюза','соль','мягчитель','ΔE','валидатор','склад','T858'];
async function load(){
 if(idx||loading)return;loading=true;
 try{const r=await fetch('/assets/search-index.json');idx=await r.json();}catch{idx=[];}
 loading=false;
}
function score(r,terms){
 const t=(r.title+' '+r.sub+' '+r.body+' '+r.keys).toLowerCase();
 let s=0;
 for(const w of terms){
  if(!t.includes(w))return 0;
  if(r.title.toLowerCase().startsWith(w))s+=14;
  else if(r.title.toLowerCase().includes(w))s+=9;
  if(r.keys.includes(w))s+=5;
  if(r.sub.toLowerCase().includes(w))s+=3;
  if(r.body.toLowerCase().includes(w))s+=2;
 }
 if(r.kind==='Раздел')s+=3;
 if(r.kind==='Программа')s+=2;
 return s;
}
function render(){
 const raw=q.value.trim().toLowerCase();
 if(!idx){list.innerHTML='<div class="pl-empty">Загружаю индекс…</div>';count.textContent='';return;}
 if(!raw){
  const recent=(()=>{try{return JSON.parse(localStorage.getItem('chroma.recent'))||[]}catch{return[]}})();
  const picks=idx.filter(r=>r.kind==='Раздел'||r.kind==='Программа').slice(0,10);
  items=picks;sel=0;
  list.innerHTML='<div class="pl-group">Быстрый переход</div>'+picks.map((r,i)=>row(r,i)).join('')
   +'<div class="pl-group">Попробуйте</div><div class="pl-sugs">'+SUG.map(s=>'<button class="pl-sug" type="button" data-s="'+esc(s)+'">'+esc(s)+'</button>').join('')+'</div>'
   +(recent.length?'<div class="pl-group">Недавнее</div>'+recent.slice(0,4).map(r=>'<button class="pl-item" type="button" data-url="'+esc(r.url)+'"><span class="pl-kind">↺</span><span class="pl-tx"><span class="pl-t">'+esc(r.title)+'</span></span><span class="pl-go">→</span></button>').join(''):'');
  count.textContent=idx.length+' записей в индексе';
  return;
 }
 const terms=raw.split(/\s+/).filter(Boolean);
 const hits=idx.map(r=>({r,s:score(r,terms)})).filter(x=>x.s>0).sort((a,b)=>b.s-a.s).slice(0,24);
 items=hits.map(x=>x.r);sel=0;
 if(!items.length){list.innerHTML='<div class="pl-empty">Ничего не найдено. Попробуйте: «мыловка», «пр. 9», «соль», «бирюза», «валидатор».</div>';count.textContent='0';return;}
 let html='',last='';
 items.forEach((r,i)=>{
  if(r.kind!==last){html+='<div class="pl-group">'+esc(r.kind)+'</div>';last=r.kind;}
  html+=row(r,i);
 });
 list.innerHTML=html;count.textContent=items.length+' совпадений';
}
function row(r,i){
 return '<button class="pl-item'+(i===sel?' on':'')+'" type="button" role="option" aria-selected="'+(i===sel)+'" data-i="'+i+'" data-url="'+esc(r.url)+'">'
 +'<span class="pl-kind '+(KIND[r.kind]||'')+'">'+esc(r.kind)+'</span>'
 +'<span class="pl-tx"><span class="pl-t">'+esc(r.title)+'</span><span class="pl-s">'+esc(r.sub)+'</span></span>'
 +'<span class="pl-go">→</span></button>';
}
function move(d){
 if(!items.length)return;
 sel=(sel+d+items.length)%items.length;
 [...list.querySelectorAll('.pl-item[data-i]')].forEach(b=>{
  const on=+b.dataset.i===sel;b.classList.toggle('on',on);b.setAttribute('aria-selected',String(on));
  if(on)b.scrollIntoView({block:'nearest'});
 });
}
function go(url){
 if(!url)return;
 const r=items.find(x=>x.url===url)||{url,title:url};
 try{const rec=JSON.parse(localStorage.getItem('chroma.recent'))||[];
  const next=[{url:r.url,title:r.title}].concat(rec.filter(x=>x.url!==r.url)).slice(0,6);
  localStorage.setItem('chroma.recent',JSON.stringify(next));}catch{}
 dlg.close();location.href=url;
}
async function open(){
 if(!dlg.open){dlg.showModal();q.value='';render();q.focus();}
 await load();render();q.focus();
}
dlg.querySelector('#plclose').addEventListener('click',()=>dlg.close());
dlg.addEventListener('click',e=>{if(e.target===dlg)dlg.close();});
q.addEventListener('input',render);
dlg.addEventListener('keydown',e=>{
 if(e.key==='ArrowDown'){e.preventDefault();move(1);}
 else if(e.key==='ArrowUp'){e.preventDefault();move(-1);}
 else if(e.key==='Enter'){e.preventDefault();if(items[sel])go(items[sel].url);}
});
list.addEventListener('click',e=>{
 const s=e.target.closest('.pl-sug');if(s){q.value=s.dataset.s;render();q.focus();return;}
 const b=e.target.closest('.pl-item');if(b)go(b.dataset.url);
});
document.addEventListener('keydown',e=>{
 if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='k'){e.preventDefault();open();}
 if(e.key==='/'&&!/^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement.tagName)&&!dlg.open){e.preventDefault();open();}
});
document.addEventListener('click',e=>{if(e.target.closest('.cmdk')){e.preventDefault();open();}});
