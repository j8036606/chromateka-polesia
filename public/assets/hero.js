const $=s=>document.querySelector(s);
const root=$('#console');
if(root){
const TONE={light:{n:'Светлый ≤1 %',dye:0.6,salt:15,soda:8,caustic:0,fix:20,dose:15,mig:12},
 medium:{n:'Средний 1–3 %',dye:2,salt:40,soda:12,caustic:1.5,fix:40,dose:24,mig:14},
 dark:{n:'Тёмный 3–6 %',dye:4.5,salt:70,soda:18,caustic:2.5,fix:60,dose:35,mig:16},
 black:{n:'Чёрный >6 %',dye:8,salt:90,soda:22,caustic:3.5,fix:70,dose:45,mig:24}};
const LIM={load:[60,400],vol:[800,3200],grad:[0.5,4],fix:[10,90],pump:[40,100],rev:[2,8],dye:[0.1,10],ftemp:[40,98]};
const DEF={tone:'medium',load:200,vol:1600,grad:2,fix:40,pump:75,rev:4,dye:2,ftemp:60,grid:true,flow:true};
let st=Object.assign({},DEF);
try{const s=JSON.parse(localStorage.getItem('chroma.hero'));if(s&&typeof s==='object')st=Object.assign(st,s);}catch{}
function clamp(){
 if(!TONE[st.tone])st.tone='medium';
 for(const k in LIM){const v=Number(st[k]);st[k]=Number.isFinite(v)?Math.min(LIM[k][1],Math.max(LIM[k][0],v)):DEF[k];}
 st.grid=!!st.grid;st.flow=!!st.flow;
}
clamp();
function model(){
 const t=TONE[st.tone],segs=[];let temp=20,x=0;
 const push=(name,to,hold,color,kind)=>{
  const g=st.grad>0?st.grad:2,ramp=Math.abs(to-temp)/g;
  segs.push({name,x0:x,x1:x+ramp,t0:temp,t1:to,color,kind:'ramp'});x+=ramp;
  segs.push({name,x0:x,x1:x+hold,t0:to,t1:to,color,kind});x+=hold;temp=to;};
 push('Смачивание',70,14,'#e8a020','hold');
 push('Кислотная подготовка',60,12,'#e8a020','hold');
 push('Соль',60,14,'#1f6fb2','hold');
 push('Дозирование красителя',st.ftemp,t.dose,'#c22f4c','dose');
 push('Миграция',st.ftemp,t.mig,'#c22f4c','hold');
 push('Щёлочь',st.ftemp,Math.max(15,Math.round(t.dose*0.6)),'#7fb069','dose');
 push('Фиксация',st.ftemp,st.fix,'#7fb069','hold');
 push('Промывка',40,12,'#0e9aa7','rinse');
 push('Нейтрализация',50,12,'#0e9aa7','hold');
 push('Мыловка',98,st.tone==='black'?40:18,'#b0348c','soap');
 push('Горячая промывка',85,10,'#0e9aa7','rinse');
 push('Финальная промывка',40,12,'#0e9aa7','rinse');
 return{segs,total:x,tone:t};
}
function draw(m){
 const W=880,H=340,L=52,R=18,T=26,B=46,M=110,total=m.total;
 const sx=v=>L+v/total*(W-L-R),sy=v=>T+(1-v/M)*(H-T-B);
 let g='';
 if(st.grid){
  for(let y=0;y<=100;y+=20)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff12"/><text x="'+(L-8)+'" y="'+(sy(y)+4)+'" font-size="10" fill="#8f97c9" text-anchor="end" font-family="monospace">'+y+'</text>';
  for(let t=0;t<=total;t+=60)g+='<line x1="'+sx(t)+'" y1="'+T+'" x2="'+sx(t)+'" y2="'+(H-B)+'" stroke="#ffffff0d"/><text x="'+sx(t)+'" y="'+(H-22)+'" font-size="10" fill="#8f97c9" text-anchor="middle" font-family="monospace">'+t+'</text>';
 }
 let area='M'+sx(0)+' '+sy(20),line='',marks='',flow='';
 let markRow=0;
 m.segs.forEach(s=>{
  area+=' L'+sx(s.x1)+' '+sy(s.t1);
  line+='<line x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="'+s.color+'" stroke-width="'+(s.kind==='ramp'?2.4:3.4)+'" stroke-linecap="round"/>';
  if(s.kind!=='ramp'){
   flow+='<line class="cx-flow" x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="#ffffff88" stroke-width="1.6"/>';
   if(s.x1-s.x0>total*0.05){const cx=sx((s.x0+s.x1)/2),row=(markRow++)%2,yy=sy(s.t0)-(row?23:9);
    marks+='<line x1="'+cx+'" y1="'+(sy(s.t0)-4)+'" x2="'+cx+'" y2="'+(yy+3)+'" stroke="#ffffff2e" stroke-width="1"/>'
     +'<text x="'+cx+'" y="'+yy+'" font-size="10.5" fill="#eef0ff" text-anchor="middle" font-family="monospace">'+s.t0+'°/'+Math.round(s.x1-s.x0)+'′</text>'
     +'<circle cx="'+cx+'" cy="'+sy(s.t0)+'" r="3.2" fill="'+s.color+'"><title>'+s.name+' · '+s.t0+' °C · '+Math.round(s.x1-s.x0)+' мин</title></circle>';}
  }});
 area+=' L'+sx(total)+' '+sy(0)+' L'+sx(0)+' '+sy(0)+' Z';
 return '<svg class="cx-svg" viewBox="0 0 '+W+' '+H+'" role="img" aria-label="Температурный профиль крашения, '+Math.round(total)+' минут">'
 +'<defs><linearGradient id="cxg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0e9aa744"/><stop offset="1" stop-color="#0e9aa700"/></linearGradient></defs>'
 +'<path d="'+area+'" fill="url(#cxg)"/>'+g+line+flow+marks
 +'<text x="'+L+'" y="16" font-size="10" fill="#8f97c9" font-family="monospace">°C</text>'
 +'<text x="'+(W-R)+'" y="'+(H-6)+'" font-size="10" fill="#8f97c9" text-anchor="end" font-family="monospace">минуты от начала · всего '+Math.round(total)+' мин</text></svg>';
}
function facts(m){
 const lr=st.vol/st.load,dyeKg=st.dye/100*st.load;
 const h=Math.floor(m.total/60),mn=Math.round(m.total%60);
 return[['Длительность',h+' ч '+String(mn).padStart(2,'0'),''],
  ['Модуль ванны','1 : '+lr.toFixed(1),''],
  ['Краситель',dyeKg.toFixed(2)+' кг',''],
  ['Соль NaCl',(m.tone.salt*st.vol/1000).toFixed(0)+' кг',''],
  ['Вода',(st.vol/1000*7).toFixed(1)+' м³','оценка'],
  ['Пар',Math.round(st.load*1.35+st.vol*0.06)+' кг','оценка'],
  ['Себестоимость',Math.round(dyeKg*96+st.load*5.4+(st.tone==='black'?st.load*1.8:0))+' BYN','оценка'],
  ['Дозирование',m.tone.dose+' мин','по тону']];
}
function notes(m){
 const out=[],lr=st.vol/st.load;
 const add=(c,t)=>out.push('<span class="cx-note '+c+'">'+t+'</span>');
 if(st.fix<m.tone.fix)add('bad','Фиксация '+st.fix+' мин < нормы '+m.tone.fix+' мин');else add('ok','Фиксация по тону');
 if(st.grad>3)add('warn','Градиент '+st.grad+' °C/мин выше 3');else add('ok','Градиент в норме');
 if(st.pump>85)add('warn','Насос '+st.pump+' % — деформация бобин');
 else if(st.pump<60)add('warn','Насос '+st.pump+' % — риск полос');
 else add('ok','Циркуляция '+st.pump+' % · реверс '+st.rev+'/'+(10-st.rev));
 if(lr>10)add('warn','Модуль 1:'+lr.toFixed(1)+' — перерасход');else add('ok','Модуль 1:'+lr.toFixed(1));
 if(st.tone==='black'&&st.ftemp<60)add('bad','Для >6 % не ниже 60 °C');
 return out.join('');
}
const LEGEND=[['#e8a020','подготовка'],['#1f6fb2','электролит'],['#c22f4c','крашение'],['#7fb069','фиксация'],['#0e9aa7','промывки'],['#b0348c','мыловка']];
function paint(){
 const m=model(),stage=$('#cxstage');
 stage.innerHTML=draw(m)
 +'<div class="cx-out">'+facts(m).map(c=>'<div class="cx-cell"><span>'+c[0]+'</span><b>'+c[1]+'</b>'+(c[2]?'<i>'+c[2]+'</i>':'')+'</div>').join('')+'</div>'
 +'<div class="cx-notes">'+notes(m)+'</div>'
 +'<div class="cx-legend">'+LEGEND.map(l=>'<span><i data-bg="'+l[0]+'"></i>'+l[1]+'</span>').join('')+'</div>';
 stage.querySelectorAll('[data-bg]').forEach(e=>{e.style.background=e.dataset.bg;});
 root.classList.toggle('cx-noflow',!st.flow);
 const set=(id,v)=>{const o=$('#o-'+id);if(o)o.textContent=v;};
 set('tone',TONE[st.tone].n);
 set('load',st.load+' кг');set('vol',st.vol+' л');set('grad',Number(st.grad).toFixed(1)+' °C/мин');
 set('fix',st.fix+' мин');set('pump',st.pump+' %');set('rev',st.rev+' / '+(10-st.rev)+' мин');
 set('dye',Number(st.dye).toFixed(1)+' %');set('ftemp',st.ftemp+' °C');
 try{localStorage.setItem('chroma.hero',JSON.stringify(st));}catch{}
}
function sync(){
 for(const k in LIM){const i=$('#c-'+k);if(i)i.value=st[k];}
 const t=$('#c-tone');if(t)t.value=st.tone;
 const g=$('#c-grid'),f=$('#c-flow');if(g)g.checked=st.grid;if(f)f.checked=st.flow;
}
let raf=0;
function schedule(){if(raf)return;raf=requestAnimationFrame(()=>{raf=0;paint();});}
root.addEventListener('input',e=>{
 const c=e.target.closest('[data-c]');if(!c)return;const k=c.dataset.c;
 if(c.type==='checkbox')st[k]=c.checked;
 else if(k==='tone'){st.tone=c.value;const t=TONE[st.tone];st.dye=t.dye;st.fix=t.fix;sync();}
 else st[k]=parseFloat(c.value)||0;
 clamp();schedule();
});
root.addEventListener('change',e=>{const c=e.target.closest('[data-c]');if(c&&c.dataset.c==='tone')schedule();});
root.addEventListener('click',e=>{
 const b=e.target.closest('[data-a]');if(!b)return;
 const a=b.dataset.a;
 if(a==='reset')st=Object.assign({},DEF);
 if(a==='preset'){const t=TONE[st.tone];st.dye=t.dye;st.fix=t.fix;st.ftemp=60;st.grad=2;st.pump=75;st.rev=4;}
 if(a==='random'){
  const keys=Object.keys(TONE);st.tone=keys[Math.floor(Math.random()*keys.length)];
  st.load=Math.round(120+Math.random()*240);st.vol=Math.round(900+Math.random()*1900);
  st.grad=Math.round((0.5+Math.random()*3.5)*2)/2;st.fix=Math.round(15+Math.random()*70);
  st.pump=Math.round(50+Math.random()*45);st.rev=Math.round(2+Math.random()*6);
  st.dye=Math.round((0.2+Math.random()*9)*10)/10;st.ftemp=Math.round(50+Math.random()*40);}
 if(a==='svg'){
  const node=root.querySelector('svg');if(!node)return;
  const src=new XMLSerializer().serializeToString(node);
  const blob=new Blob(['<?xml version="1.0" encoding="UTF-8"?>\n'+src],{type:'image/svg+xml'});
  const link=document.createElement('a');link.href=URL.createObjectURL(blob);link.download='profil-krasheniya.svg';
  document.body.appendChild(link);link.click();setTimeout(()=>{URL.revokeObjectURL(link.href);link.remove();},400);return;}
 clamp();sync();schedule();
});
sync();paint();
}
