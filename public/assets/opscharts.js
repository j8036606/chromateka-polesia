export const HUES=['#0e9aa7','#e8a020','#c22f4c','#7fb069','#1f6fb2','#b0348c','#5a6b9e','#d33a52'];
const DEFS='<defs><pattern id="hx" width="7" height="7" patternTransform="rotate(45)" patternUnits="userSpaceOnUse"><line x1="0" y1="0" x2="0" y2="7" stroke="#ffffff66" stroke-width="2.5"/></pattern><linearGradient id="tg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#232d7a"/><stop offset="1" stop-color="#0e9aa7"/></linearGradient><linearGradient id="ag" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0e9aa755"/><stop offset="1" stop-color="#0e9aa700"/></linearGradient></defs>';
const pol=(c,r,a)=>[c[0]+r*Math.cos(a*Math.PI/180),c[1]+r*Math.sin(a*Math.PI/180)];
const arc=(c,r,a0,a1)=>{const[x0,y0]=pol(c,r,a0),[x1,y1]=pol(c,r,a1);return 'M'+x0+' '+y0+' A'+r+' '+r+' 0 '+((a1-a0)>180?1:0)+' 1 '+x1+' '+y1;};
export function gauge(pct,target,accent){const c=[130,120],r=92,a0=150,a1=390,ae=a0+240*Math.min(100,Math.max(0,pct))/100,at=a0+240*target/100;
 const[t0x,t0y]=pol(c,r+13,at),[t1x,t1y]=pol(c,r-13,at);
 return '<svg viewBox="0 0 260 200" class="chart gauge" role="img" aria-label="RFT '+pct+' процентов">'+DEFS
 +'<path d="'+arc(c,r,a0,a1)+'" stroke="#ffffff1a" stroke-width="20" fill="none" stroke-linecap="round"/>'
 +'<path d="'+arc(c,r,a0,Math.max(a0+0.1,ae))+'" stroke="'+accent+'" stroke-width="20" fill="none" stroke-linecap="round"/>'
 +'<line x1="'+t0x+'" y1="'+t0y+'" x2="'+t1x+'" y2="'+t1y+'" stroke="#e8a020" stroke-width="4"/>'
 +'<text x="130" y="118" font-size="46" font-weight="700" fill="#fff" text-anchor="middle">'+pct+'%</text>'
 +'<text x="130" y="144" font-size="13" fill="#b9bfe4" text-anchor="middle">right-first-time</text>'
 +'<text x="130" y="170" font-size="12" fill="#e8a020" text-anchor="middle">цель '+target+'% · '+(pct-target>=0?'+':'')+(pct-target)+' п.п.</text></svg>';}
export function trend(ws){if(!ws.length)return '<p class="muted">Нет данных за период</p>';
 const W=720,H=230,L=42,R=14,T=18,Bm=34,n=ws.length;
 const sx=i=>L+(n===1?0:i/(n-1)*(W-L-R)),sy=v=>T+(1-v/100)*(H-T-Bm);
 let g='';for(let y=0;y<=100;y+=25)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff14"/><text x="'+(L-6)+'" y="'+(sy(y)+4)+'" font-size="10" fill="#b9bfe4" text-anchor="end">'+y+'%</text>';
 const p1=ws.map((w,i)=>sx(i)+','+sy(w.rft)).join(' '),p2=ws.map((w,i)=>sx(i)+','+sy(w.rework)).join(' ');
 let pts='';ws.forEach((w,i)=>{pts+='<circle cx="'+sx(i)+'" cy="'+sy(w.rft)+'" r="4" fill="'+HUES[0]+'"/><text x="'+sx(i)+'" y="'+(sy(w.rft)-10)+'" font-size="10" fill="#eef0ff" text-anchor="middle">'+w.rft+'</text><circle cx="'+sx(i)+'" cy="'+sy(w.rework)+'" r="3.5" fill="'+HUES[2]+'"/><text x="'+sx(i)+'" y="'+(H-12)+'" font-size="9" fill="#b9bfe4" text-anchor="middle">'+w.k+'</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Тренд RFT по неделям">'+DEFS+g
 +'<polygon points="'+L+','+sy(0)+' '+p1+' '+sx(n-1)+','+sy(0)+'" fill="url(#ag)"/>'
 +'<polyline points="'+p1+'" fill="none" stroke="'+HUES[0]+'" stroke-width="3"/>'
 +'<polyline points="'+p2+'" fill="none" stroke="'+HUES[2]+'" stroke-width="2.5" stroke-dasharray="7 5"/>'+pts+'</svg>';}
export function paretoSVG(items){if(!items.length)return '<p class="muted">Дефектов нет</p>';
 const W=720,H=250,L=40,R=40,T=18,Bm=64,max=Math.max(...items.map(i=>i.v)),bw=(W-L-R)/items.length;
 let g='';items.forEach((it,i)=>{const h=(it.v/max)*(H-T-Bm),x=L+i*bw+bw*.16,y=H-Bm-h;
  g+='<rect x="'+x+'" y="'+y+'" width="'+bw*.68+'" height="'+h+'" rx="4" fill="'+HUES[i%8]+'"/>'
  +(i%2?'<rect x="'+x+'" y="'+y+'" width="'+bw*.68+'" height="'+h+'" rx="4" fill="url(#hx)"/>':'')
  +'<text x="'+(x+bw*.34)+'" y="'+(y-6)+'" font-size="11" fill="#fff" text-anchor="middle">'+it.v+'</text>'
  +'<text x="'+(x+bw*.34)+'" y="'+(H-Bm+16)+'" font-size="9.5" fill="#b9bfe4" text-anchor="middle">'+it.k.slice(0,13)+'</text>'
  +'<text x="'+(x+bw*.34)+'" y="'+(H-Bm+30)+'" font-size="9" fill="#8f97c9" text-anchor="middle">'+it.cum+'%</text>';});
 const cp=items.map((it,i)=>(L+i*bw+bw*.5)+','+(T+(1-it.cum/100)*(H-T-Bm))).join(' ');
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Парето дефектов">'+DEFS
 +'<line x1="'+L+'" y1="'+(T+.2*(H-T-Bm))+'" x2="'+(W-R)+'" y2="'+(T+.2*(H-T-Bm))+'" stroke="#e8a020" stroke-dasharray="6 4"/><text x="'+(W-R)+'" y="'+(T+.2*(H-T-Bm)-5)+'" font-size="10" fill="#e8a020" text-anchor="end">80 %</text>'
 +g+'<polyline points="'+cp+'" fill="none" stroke="#e8a020" stroke-width="2.5"/></svg>';}
export function hist(bs){const bins=[0,.5,.8,1,1.5,2,99],lab=['<0,5','0,5–0,8','0,8–1,0','1,0–1,5','1,5–2,0','>2,0'],c=[0,0,0,0,0,0];
 bs.filter(b=>b.status!=='run').forEach(b=>{for(let i=0;i<6;i++)if(b.dE>=bins[i]&&b.dE<bins[i+1]){c[i]++;break;}});
 const W=720,H=200,L=40,R=14,T=18,Bm=42,max=Math.max(...c,1),bw=(W-L-R)/6;
 let g='';c.forEach((v,i)=>{const h=v/max*(H-T-Bm),x=L+i*bw+bw*.15,y=H-Bm-h;
  g+='<rect x="'+x+'" y="'+y+'" width="'+bw*.7+'" height="'+h+'" rx="4" fill="'+(i<3?HUES[3]:i<4?HUES[1]:HUES[2])+'"/>'+(i%2?'<rect x="'+x+'" y="'+y+'" width="'+bw*.7+'" height="'+h+'" rx="4" fill="url(#hx)"/>':'')
  +'<text x="'+(x+bw*.35)+'" y="'+(y-6)+'" font-size="11" fill="#fff" text-anchor="middle">'+v+'</text><text x="'+(x+bw*.35)+'" y="'+(H-16)+'" font-size="10" fill="#b9bfe4" text-anchor="middle">'+lab[i]+'</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Распределение ΔE">'+DEFS+g+'<text x="'+L+'" y="12" font-size="10" fill="#8f97c9">ΔE2000 · допуск ≤ 1,0</text></svg>';}
export function hbars(items,unit){if(!items.length)return '<p class="muted">Нет данных</p>';
 const W=720,rh=32,H=items.length*rh+16,max=Math.max(...items.map(i=>i.pct),100);
 let g='';items.forEach((it,i)=>{const w=it.pct/max*(W-300),y=i*rh+10;
  g+='<text x="0" y="'+(y+14)+'" font-size="12" fill="#b9bfe4">'+it.k+'</text><rect x="200" y="'+y+'" width="'+w+'" height="20" rx="5" fill="'+HUES[i%8]+'"/>'+(i%2?'<rect x="200" y="'+y+'" width="'+w+'" height="20" rx="5" fill="url(#hx)"/>':'')
  +'<text x="'+(206+w)+'" y="'+(y+15)+'" font-size="12" fill="#eef0ff">'+it.pct+unit+' · '+it.t+' парт.</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart" role="img" aria-label="Разрез по '+unit+'">'+DEFS+g+'</svg>';}
export function donut(items){const tot=items.reduce((s,i)=>s+i.v,0)||1,r=72,C=2*Math.PI*r;let off=0,g='';
 items.forEach((it,i)=>{const len=it.v/tot*C;g+='<circle cx="110" cy="110" r="'+r+'" fill="none" stroke="'+HUES[i%8]+'" stroke-width="26" stroke-dasharray="'+len+' '+(C-len)+'" stroke-dashoffset="'+(-off)+'" transform="rotate(-90 110 110)"/>';off+=len;});
 return '<svg viewBox="0 0 220 220" class="chart donut" role="img" aria-label="Структура склада">'+DEFS+g+'<text x="110" y="106" font-size="20" font-weight="700" fill="#fff" text-anchor="middle">'+Math.round(tot).toLocaleString('ru-RU')+'</text><text x="110" y="128" font-size="11" fill="#b9bfe4" text-anchor="middle">BYN на складе</text></svg>';}
export function spark(vals){if(!vals.length)return '';const W=90,H=24,max=Math.max(...vals,1),min=Math.min(...vals,0);
 const p=vals.map((v,i)=>(i/(vals.length-1||1)*W)+','+(H-(v-min)/((max-min)||1)*H)).join(' ');
 return '<svg viewBox="0 0 '+W+' '+H+'" class="spark" aria-hidden="true"><polyline points="'+p+'" fill="none" stroke="#0e9aa7" stroke-width="2"/></svg>';}
