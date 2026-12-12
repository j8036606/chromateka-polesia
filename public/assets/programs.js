const secs=[...document.querySelectorAll('.prog-sec')];
const chips=[...document.querySelectorAll('.toc a[data-chip]')];
const search=document.getElementById('psearch');
const found=document.getElementById('pfound');
function counts(){
 let total=0;
 secs.forEach(sec=>{
  const rows=[...sec.querySelectorAll('.steps-t tbody tr')];
  const vis=rows.filter(r=>!r.hidden).length;
  total+=vis;
  const c=sec.querySelector('.pcount');
  if(c)c.textContent=search&&search.value.trim()?('показано шагов: '+vis+' из '+rows.length):('шагов: '+rows.length);
 });
 if(found)found.textContent=search&&search.value.trim()?('Найдено шагов: '+total):'';
}
function filter(){
 const q=(search&&search.value||'').trim().toLowerCase();
 secs.forEach(sec=>{
  const rows=[...sec.querySelectorAll('.steps-t tbody tr')];
  rows.forEach(r=>{r.hidden=!!q&&!r.textContent.toLowerCase().includes(q);});
  if(q)sec.classList.remove('collapsed');
 });
 counts();
}
function setCollapsed(sec,on){
 sec.classList.toggle('collapsed',on);
 const b=sec.querySelector('.prog-toggle');
 if(b){b.textContent=on?'Развернуть':'Свернуть';b.setAttribute('aria-expanded',String(!on));}
}
document.addEventListener('click',e=>{
 const t=e.target.closest('.prog-toggle');
 if(t){const sec=document.getElementById(t.dataset.toggle);if(sec)setCollapsed(sec,!sec.classList.contains('collapsed'));return;}
 if(e.target.id==='pexpand'){secs.forEach(s=>setCollapsed(s,false));return;}
 if(e.target.id==='pcollapse'){secs.forEach(s=>setCollapsed(s,true));return;}
 if(e.target.id==='pprint'){window.print();return;}
});
if(search){search.addEventListener('input',filter);}
if('IntersectionObserver' in window){
 const io=new IntersectionObserver(entries=>{
  entries.forEach(en=>{
   if(!en.isIntersecting)return;
   const id=en.target.id;
   chips.forEach(c=>c.classList.toggle('on',c.dataset.chip===id));
  });
 },{rootMargin:'-120px 0px -70% 0px',threshold:0});
 secs.forEach(s=>io.observe(s));
}
counts();

const qs=new URLSearchParams(location.search);
const step=qs.get("s");
if(step&&search){search.value=step;filter();}
if(location.hash){const t=document.querySelector(location.hash);if(t)setTimeout(()=>t.scrollIntoView({behavior:"smooth",block:"start"}),120);}
