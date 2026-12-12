if('serviceWorker' in navigator){addEventListener('load',()=>navigator.serviceWorker.register('/sw.js').catch(()=>{}));}
document.querySelectorAll('[data-year]').forEach(e=>e.textContent=new Date().getFullYear());
const reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;
const bar=document.createElement('div');bar.className='progress';bar.setAttribute('aria-hidden','true');document.body.appendChild(bar);
const top=document.createElement('button');top.className='totop';top.type='button';top.textContent='↑';top.setAttribute('aria-label','Наверх');
top.addEventListener('click',()=>scrollTo({top:0,behavior:reduce?'auto':'smooth'}));document.body.appendChild(top);
let tick=false;
function onScroll(){
 if(tick)return;tick=true;
 requestAnimationFrame(()=>{
  const h=document.documentElement.scrollHeight-innerHeight;
  bar.style.width=(h>0?Math.min(100,scrollY/h*100):0)+'%';
  top.classList.toggle('on',scrollY>600);
  tick=false;});
}
addEventListener('scroll',onScroll,{passive:true});onScroll();
const path=location.pathname.replace(/\/$/,'')||'/';
document.querySelectorAll('header nav a').forEach(a=>{
 try{const u=new URL(a.href,location.origin);if(u.origin===location.origin&&(u.pathname.replace(/\/$/,'')||'/')===path)a.setAttribute('aria-current','page');}catch{}});
if('ResizeObserver' in window){
 const ro=new ResizeObserver(entries=>{entries.forEach(en=>{
  const el=en.target;el.classList.toggle('has-overflow',el.scrollWidth>el.clientWidth+2);});});
 document.querySelectorAll('.tablewrap').forEach(el=>{
  ro.observe(el);
  el.addEventListener('scroll',()=>{el.classList.toggle('scrolled',el.scrollLeft>4);},{passive:true});
 });
}

if('IntersectionObserver' in window && !matchMedia('(prefers-reduced-motion: reduce)').matches){
 const io=new IntersectionObserver(en=>{en.forEach(x=>{if(x.isIntersecting){x.target.classList.add('in');io.unobserve(x.target);}});},{rootMargin:'0px 0px -8% 0px',threshold:.08});
 document.querySelectorAll('.tile,.metric,.machine').forEach((el,i)=>{el.classList.add('reveal');el.style.transitionDelay=(Math.min(i,8)*40)+'ms';io.observe(el);});
}
