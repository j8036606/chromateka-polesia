import fs from 'node:fs/promises';
import zlib from 'node:zlib';
const OUT='public/assets';
const T=(()=>{const t=new Int32Array(256);for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?0xEDB88320^(c>>>1):c>>>1;t[n]=c;}return t;})();
const crc=b=>{let c=-1;for(let i=0;i<b.length;i++)c=T[(c^b[i])&255]^(c>>>8);return (c^-1)>>>0;};
function chunk(type,data){const l=Buffer.alloc(4);l.writeUInt32BE(data.length,0);
 const td=Buffer.concat([Buffer.from(type,'ascii'),data]);const cr=Buffer.alloc(4);cr.writeUInt32BE(crc(td),0);
 return Buffer.concat([l,td,cr]);}
function png(w,h,rgba){const ih=Buffer.alloc(13);ih.writeUInt32BE(w,0);ih.writeUInt32BE(h,4);
 ih[8]=8;ih[9]=6;const raw=Buffer.alloc((w*4+1)*h);
 for(let y=0;y<h;y++){raw[y*(w*4+1)]=0;rgba.copy(raw,y*(w*4+1)+1,y*w*4,(y+1)*w*4);}
 return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',ih),chunk('IDAT',zlib.deflateSync(raw,{level:9})),chunk('IEND',Buffer.alloc(0))]);}
const hex=s=>[parseInt(s.slice(1,3),16),parseInt(s.slice(3,5),16),parseInt(s.slice(5,7),16)];
const GOLD=hex('#F2C14E'),BT=hex('#123029'),BB=hex('#071411'),TURQ=hex('#1FA98F'),AMBER=hex('#E3A21A'),RED=hex('#C42B45'),LIGHT=hex('#FFE9C2');
const BASE=[
 {t:'rr',x:0,y:0,w:64,h:64,r:14,c:GOLD},
 {t:'bg',x:1.8,y:1.8,w:60.4,h:60.4,r:12.4},
 {t:'el',x:32,y:51,rx:13,ry:3,a:0,c:GOLD},
 {t:'pg',p:[[22,50],[42,50],[38,18],[26,18]],c:TURQ},
 {t:'rc',x:25.8,y:22,w:12.4,h:2.2,c:AMBER},
 {t:'rc',x:25.05,y:28,w:13.9,h:2.2,c:AMBER},
 {t:'rc',x:24.3,y:34,w:15.4,h:2.2,c:AMBER},
 {t:'rc',x:23.55,y:40,w:16.9,h:2.2,c:AMBER},
 {t:'pg',p:[[41.5,15],[50.5,15],[46,4]],c:RED},
 {t:'ci',x:46,y:15,r:4.6,c:RED},
 {t:'ci',x:44.2,y:13,r:1.5,c:LIGHT},
 {t:'ci',x:32,y:15,r:2.4,c:GOLD}
];
function scaled(shapes,k){
 const m=v=>32+(v-32)*k;
 return shapes.map(s=>{
  if(s.t==='rr'||s.t==='bg')return{...s,x:m(s.x),y:m(s.y),w:s.w*k,h:s.h*k,r:s.r*k};
  if(s.t==='rc')return{...s,x:m(s.x),y:m(s.y),w:s.w*k,h:s.h*k};
  if(s.t==='ci')return{...s,x:m(s.x),y:m(s.y),r:s.r*k};
  if(s.t==='el')return{...s,x:m(s.x),y:m(s.y),rx:s.rx*k,ry:s.ry*k};
  return{...s,p:s.p.map(([a,b])=>[m(a),m(b)])};
 });
}
function inRR(u,v,s){if(u<s.x||u>s.x+s.w||v<s.y||v>s.y+s.h)return false;
 const cx=Math.min(Math.max(u,s.x+s.r),s.x+s.w-s.r),cy=Math.min(Math.max(v,s.y+s.r),s.y+s.h-s.r);
 const dx=u-cx,dy=v-cy;return dx*dx+dy*dy<=s.r*s.r||(u>=s.x+s.r&&u<=s.x+s.w-s.r)||(v>=s.y+s.r&&v<=s.y+s.h-s.r);}
function inPG(u,v,p){let ins=false;for(let i=0,j=p.length-1;i<p.length;j=i++){
 const xi=p[i][0],yi=p[i][1],xj=p[j][0],yj=p[j][1];
 if(((yi>v)!==(yj>v))&&(u<(xj-xi)*(v-yi)/(yj-yi)+xi))ins=!ins;}return ins;}
function hit(u,v,s){
 if(s.t==='rr'||s.t==='bg')return inRR(u,v,s);
 if(s.t==='rc')return u>=s.x&&u<=s.x+s.w&&v>=s.y&&v<=s.y+s.h;
 if(s.t==='ci'){const dx=u-s.x,dy=v-s.y;return dx*dx+dy*dy<=s.r*s.r;}
 if(s.t==='el'){const dx=u-s.x,dy=v-s.y;return (dx*dx)/(s.rx*s.rx)+(dy*dy)/(s.ry*s.ry)<=1;}
 return inPG(u,v,s.p);
}
function render(size,ss,shapes){
 const N=size*ss,k=64/N,buf=Buffer.alloc(size*size*4);
 for(let py=0;py<size;py++)for(let px=0;px<size;px++){
  let r=0,g=0,b=0,a=0;
  for(let sy=0;sy<ss;sy++)for(let sx=0;sx<ss;sx++){
   const u=(px*ss+sx+0.5)*k,v=(py*ss+sy+0.5)*k;let col=null;
   for(const s of shapes){if(hit(u,v,s)){
    if(s.t==='bg'){const t=Math.min(1,Math.max(0,(v-1.8)/60.4));
     col=[BT[0]+(BB[0]-BT[0])*t,BT[1]+(BB[1]-BT[1])*t,BT[2]+(BB[2]-BT[2])*t];}
    else col=s.c;}}
   if(col){r+=col[0];g+=col[1];b+=col[2];a+=255;}
  }
  const n=ss*ss,o=(py*size+px)*4,cov=a/n;
  if(cov>0){const f=n/(a/255);buf[o]=Math.min(255,Math.round(r/255*f));buf[o+1]=Math.min(255,Math.round(g/255*f));buf[o+2]=Math.min(255,Math.round(b/255*f));}
  buf[o+3]=Math.round(cov);
 }
 return png(size,size,buf);
}
await fs.mkdir(OUT,{recursive:true});
for(const [name,size,k,ss] of [['pwa-192.png',192,1,3],['pwa-512.png',512,1,2],['pwa-maskable-512.png',512,0.74,2]]){
 const b=render(size,ss,scaled(BASE,k));
 await fs.writeFile(OUT+'/'+name,b);
 console.log('OK   '+name+' · '+size+'×'+size+' · '+Math.round(b.length/1024)+' КБ');
}
