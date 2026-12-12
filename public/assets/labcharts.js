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
