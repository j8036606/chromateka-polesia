import {norm} from './pdata.js';
const COL={'смачивание':'#e8a020','уксус':'#e8a020','соль':'#1f6fb2','миграция':'#c22f4c','фиксация':'#7fb069','нейтрализация':'#0e9aa7','мыловка':'#b0348c','промывка':'#0e9aa7','охлаждение':'#5a6b9e','dose':'#c22f4c','ramp':'#8f97c9'};
export function timeline(p){let t=20,x=0;const segs=[];
 for(const s of norm(p)){
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3,r=Math.abs(s.temp-t)/g;
   segs.push({x0:x,x1:x+r,t0:t,t1:s.temp,k:'ramp'});x+=r;
   segs.push({x0:x,x1:x+(s.hold||0),t0:s.temp,t1:s.temp,k:s.label});x+=(s.hold||0);t=s.temp;}
  if(s.fn==='dose'){segs.push({x0:x,x1:x+s.min,t0:t,t1:t,k:'dose'});x+=s.min;}
  if(s.fn==='transfer'){t=s.temp;}
 }
 return{segs,total:x||1};}
export function profileSVG(p){const{segs,total}=timeline(p);const W=760,H=240,L=44,R=12,T=24,B=36,M=110;
 const sx=v=>L+v/total*(W-L-R),sy=v=>T+(1-v/M)*(H-T-B);
 let g='';for(let y=0;y<=100;y+=20)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff22"/><text x="'+(L-6)+'" y="'+(sy(y)+4)+'" font-size="10" fill="#b9bfe4" text-anchor="end">'+y+'</text>';
 for(let m=0;m<=total;m+=60)g+='<text x="'+sx(m)+'" y="'+(H-14)+'" font-size="10" fill="#b9bfe4" text-anchor="middle">'+m+'</text>';
 let path='';segs.forEach(s=>{path+='<line x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="'+(COL[s.k]||'#8f97c9')+'" stroke-width="3"/>';
  if(s.x1-s.x0>8&&s.k!=='ramp')path+='<text x="'+sx((s.x0+s.x1)/2)+'" y="'+(sy(s.t0)-7)+'" font-size="9" fill="#eef0ff" text-anchor="middle">'+s.t0+'°/'+Math.round(s.x1-s.x0)+'′</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart"><text x="'+L+'" y="14" font-size="10" fill="#b9bfe4">°C</text><text x="'+(W-R)+'" y="'+(H-2)+'" font-size="10" fill="#b9bfe4" text-anchor="end">мин · всего ≈'+Math.round(total)+'</text>'+g+path+'</svg>';}
export function phases(p){const S=norm(p);const acc={};const add=(k,v)=>acc[k]=(acc[k]||0)+v;
 let t=20;
 S.forEach(s=>{
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3,r=Math.abs(s.temp-t)/g;add(s.temp>t?'Нагрев':'Охлаждение',r);add('Выдержки',s.hold||0);t=s.temp;}
  if(s.fn==='dose')add('Дозирование',s.min);
  if(s.fn==='drain')add('Сливы',s.min);
  if(s.fn==='transfer'){add('Перекачки',s.min);t=s.temp;}
  if(s.fn==='call')add('Вызовы оператора',2);
 });
 return acc;}
export function barsSVG(acc){const e=Object.entries(acc).filter(([,v])=>v>0).sort((a,b)=>b[1]-a[1]);const max=Math.max(...e.map(x=>x[1]),1);
 const W=760,rowH=30,H=e.length*rowH+20;
 let g='';e.forEach(([k,v],i)=>{const w=(v/max)*(W-230);const y=i*rowH+14;
  g+='<text x="0" y="'+(y+13)+'" font-size="12" fill="#b9bfe4">'+k+'</text><rect x="180" y="'+y+'" width="'+w+'" height="18" rx="4" fill="'+(COL[k]||'#0e9aa7')+'"/><text x="'+(186+w)+'" y="'+(y+13)+'" font-size="12" fill="#eef0ff">'+Math.round(v)+' мин</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart">'+g+'</svg>';}
export function resources(p){const S=norm(p);const V=p.meta.volume;let heat=0,t=20,fills=0;
 S.forEach(s=>{if(s.fn==='transfer'){fills++;t=s.temp;}
  if(s.fn==='temp'&&s.temp>t){heat+=V*4.186*(s.temp-t)/1000;t=s.temp;}});
 return{water:fills*V,steam:Math.round(heat/2.1),energy:Math.round(heat),fills};}
