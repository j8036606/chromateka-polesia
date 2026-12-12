set -e
cd ~/chromateka-polesia
mkdir -p tools public/assets

cat > public/assets/polesia-team.svg <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64" role="img" aria-label="ОАО Полесье — команда лаборатории">
<defs>
<linearGradient id="bg" x1="0" y1="0" x2="0.4" y2="1"><stop offset="0" stop-color="#153A31"/><stop offset="1" stop-color="#06120F"/></linearGradient>
<linearGradient id="scarf" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F0455C"/><stop offset="1" stop-color="#B81F35"/></linearGradient>
<linearGradient id="hairL" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F3D68C"/><stop offset="1" stop-color="#D9AE55"/></linearGradient>
<linearGradient id="hairC" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5A3D2C"/><stop offset="1" stop-color="#3A2618"/></linearGradient>
</defs>
<rect width="64" height="64" rx="14" fill="url(#bg)"/>
<rect x="0.9" y="0.9" width="62.2" height="62.2" rx="13.2" fill="none" stroke="#F2C14E" stroke-opacity="0.55" stroke-width="1.6"/>
<polygon points="5,58 6,47 9,40 13,37 21,37 25,40 28,47 29,58" fill="#F2F5F3"/>
<polygon points="35,58 36,47 39,40 43,37 51,37 55,40 58,47 59,58" fill="#F2F5F3"/>
<polygon points="19,58 20,45 24,37 28,34 36,34 40,37 44,45 45,58" fill="#1B2622"/>
<polygon points="11,38 23,38 17,51" fill="url(#scarf)"/>
<polygon points="41,38 53,38 47,51" fill="url(#scarf)"/>
<polygon points="25,36 39,36 32,51" fill="url(#scarf)"/>
<rect x="14.5" y="29" width="5" height="9" fill="#E9C6A6"/>
<rect x="44.5" y="29" width="5" height="9" fill="#E9C6A6"/>
<rect x="29" y="27" width="6" height="10" fill="#E9C6A6"/>
<circle cx="17" cy="39" r="2.7" fill="#C42B45"/>
<circle cx="47" cy="39" r="2.7" fill="#C42B45"/>
<circle cx="32" cy="37" r="3.1" fill="#C42B45"/>
<ellipse cx="25.5" cy="12" rx="3.2" ry="6.2" transform="rotate(-35 25.5 12)" fill="url(#hairL)"/>
<circle cx="17" cy="22" r="8.2" fill="url(#hairL)"/>
<circle cx="47" cy="22" r="8.2" fill="url(#hairL)"/>
<circle cx="32" cy="8.6" r="4.4" fill="url(#hairC)"/>
<circle cx="47" cy="10.4" r="3.9" fill="url(#hairL)"/>
<circle cx="32" cy="20" r="9.4" fill="url(#hairC)"/>
<circle cx="17" cy="25" r="7.1" fill="#F4D9BE"/>
<circle cx="47" cy="25" r="7.1" fill="#F4D9BE"/>
<circle cx="32" cy="23" r="8.1" fill="#F4D9BE"/>
<circle cx="14.6" cy="24.4" r="0.95" fill="#2A1F18"/>
<circle cx="19.4" cy="24.4" r="0.95" fill="#2A1F18"/>
<circle cx="44.6" cy="24.4" r="0.95" fill="#2A1F18"/>
<circle cx="49.4" cy="24.4" r="0.95" fill="#2A1F18"/>
<circle cx="29.3" cy="22.4" r="1.05" fill="#2A1F18"/>
<circle cx="34.7" cy="22.4" r="1.05" fill="#2A1F18"/>
<path d="M14.9 28.2q2.1 1.6 4.2 0" fill="none" stroke="#C98F6E" stroke-width="0.9" stroke-linecap="round"/>
<path d="M44.9 28.2q2.1 1.6 4.2 0" fill="none" stroke="#C98F6E" stroke-width="0.9" stroke-linecap="round"/>
<path d="M29.2 26.6q2.8 2 5.6 0" fill="none" stroke="#C98F6E" stroke-width="1" stroke-linecap="round"/>
</svg>
EOF

cat > tools/favicon.mjs <<'EOF'
import fs from 'node:fs/promises';
import zlib from 'node:zlib';
const OUT='public/assets';
const T=(()=>{const t=new Int32Array(256);for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?0xEDB88320^(c>>>1):c>>>1;t[n]=c;}return t;})();
function crc(buf){let c=-1;for(let i=0;i<buf.length;i++)c=T[(c^buf[i])&255]^(c>>>8);return (c^-1)>>>0;}
function chunk(type,data){
 const len=Buffer.alloc(4);len.writeUInt32BE(data.length,0);
 const td=Buffer.concat([Buffer.from(type,'ascii'),data]);
 const cr=Buffer.alloc(4);cr.writeUInt32BE(crc(td),0);
 return Buffer.concat([len,td,cr]);
}
function png(w,h,rgba){
 const ihdr=Buffer.alloc(13);
 ihdr.writeUInt32BE(w,0);ihdr.writeUInt32BE(h,4);
 ihdr[8]=8;ihdr[9]=6;ihdr[10]=0;ihdr[11]=0;ihdr[12]=0;
 const raw=Buffer.alloc((w*4+1)*h);
 for(let y=0;y<h;y++){raw[y*(w*4+1)]=0;rgba.copy(raw,y*(w*4+1)+1,y*w*4,(y+1)*w*4);}
 return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',ihdr),chunk('IDAT',zlib.deflateSync(raw,{level:9})),chunk('IEND',Buffer.alloc(0))]);
}
const hex=s=>[parseInt(s.slice(1,3),16),parseInt(s.slice(3,5),16),parseInt(s.slice(5,7),16)];
const GOLD=hex('#F2C14E'),BG_T=hex('#153A31'),BG_B=hex('#06120F'),WHITE=hex('#F2F5F3'),DARK=hex('#1B2622'),
      SKIN=hex('#F4D9BE'),NECK=hex('#E9C6A6'),BLOND=hex('#E8C87A'),BROWN=hex('#4A3226'),RED=hex('#E23A4E'),KNOT=hex('#C42B45'),EYE=hex('#2A1F18');
const SH=[
 {t:'rr',x:0,y:0,w:64,h:64,r:14,c:GOLD},
 {t:'bg',x:1.8,y:1.8,w:60.4,h:60.4,r:12.4},
 {t:'pg',p:[[5,58],[6,47],[9,40],[13,37],[21,37],[25,40],[28,47],[29,58]],c:WHITE},
 {t:'pg',p:[[35,58],[36,47],[39,40],[43,37],[51,37],[55,40],[58,47],[59,58]],c:WHITE},
 {t:'pg',p:[[19,58],[20,45],[24,37],[28,34],[36,34],[40,37],[44,45],[45,58]],c:DARK},
 {t:'pg',p:[[11,38],[23,38],[17,51]],c:RED},
 {t:'pg',p:[[41,38],[53,38],[47,51]],c:RED},
 {t:'pg',p:[[25,36],[39,36],[32,51]],c:RED},
 {t:'rc',x:14.5,y:29,w:5,h:9,c:NECK},
 {t:'rc',x:44.5,y:29,w:5,h:9,c:NECK},
 {t:'rc',x:29,y:27,w:6,h:10,c:NECK},
 {t:'ci',x:17,y:39,r:2.7,c:KNOT},
 {t:'ci',x:47,y:39,r:2.7,c:KNOT},
 {t:'ci',x:32,y:37,r:3.1,c:KNOT},
 {t:'el',x:25.5,y:12,rx:3.2,ry:6.2,a:-35,c:BLOND},
 {t:'ci',x:17,y:22,r:8.2,c:BLOND},
 {t:'ci',x:47,y:22,r:8.2,c:BLOND},
 {t:'ci',x:32,y:8.6,r:4.4,c:BROWN},
 {t:'ci',x:47,y:10.4,r:3.9,c:BLOND},
 {t:'ci',x:32,y:20,r:9.4,c:BROWN},
 {t:'ci',x:17,y:25,r:7.1,c:SKIN},
 {t:'ci',x:47,y:25,r:7.1,c:SKIN},
 {t:'ci',x:32,y:23,r:8.1,c:SKIN},
 {t:'ci',x:14.6,y:24.4,r:0.95,c:EYE},
 {t:'ci',x:19.4,y:24.4,r:0.95,c:EYE},
 {t:'ci',x:44.6,y:24.4,r:0.95,c:EYE},
 {t:'ci',x:49.4,y:24.4,r:0.95,c:EYE},
 {t:'ci',x:29.3,y:22.4,r:1.05,c:EYE},
 {t:'ci',x:34.7,y:22.4,r:1.05,c:EYE}
];
function inRR(u,v,s){
 const x=s.x,y=s.y,w=s.w,h=s.h,r=s.r;
 if(u<x||u>x+w||v<y||v>y+h)return false;
 const cx=Math.min(Math.max(u,x+r),x+w-r),cy=Math.min(Math.max(v,y+r),y+h-r);
 const dx=u-cx,dy=v-cy;
 return dx*dx+dy*dy<=r*r || (u>=x+r&&u<=x+w-r)||(v>=y+r&&v<=y+h-r);
}
function inPG(u,v,p){
 let inside=false;
 for(let i=0,j=p.length-1;i<p.length;j=i++){
  const xi=p[i][0],yi=p[i][1],xj=p[j][0],yj=p[j][1];
  if(((yi>v)!==(yj>v))&&(u<(xj-xi)*(v-yi)/(yj-yi)+xi))inside=!inside;
 }
 return inside;
}
function hit(u,v,s){
 if(s.t==='rr'||s.t==='bg')return inRR(u,v,s);
 if(s.t==='rc')return u>=s.x&&u<=s.x+s.w&&v>=s.y&&v<=s.y+s.h;
 if(s.t==='ci'){const dx=u-s.x,dy=v-s.y;return dx*dx+dy*dy<=s.r*s.r;}
 if(s.t==='el'){
  const a=s.a*Math.PI/180,co=Math.cos(-a),si=Math.sin(-a);
  const dx=u-s.x,dy=v-s.y,rx=dx*co-dy*si,ry=dx*si+dy*co;
  return (rx*rx)/(s.rx*s.rx)+(ry*ry)/(s.ry*s.ry)<=1;
 }
 if(s.t==='pg')return inPG(u,v,s.p);
 return false;
}
function render(size,ss){
 const N=size*ss,k=64/N,buf=Buffer.alloc(size*size*4);
 for(let py=0;py<size;py++){
  for(let px=0;px<size;px++){
   let r=0,g=0,b=0,a=0;
   for(let sy=0;sy<ss;sy++)for(let sx=0;sx<ss;sx++){
    const u=(px*ss+sx+0.5)*k,v=(py*ss+sy+0.5)*k;
    let col=null;
    for(let i=0;i<SH.length;i++){
     const s=SH[i];
     if(hit(u,v,s)){
      if(s.t==='bg'){const t=Math.min(1,Math.max(0,(v-1.8)/60.4));
       col=[BG_T[0]+(BG_B[0]-BG_T[0])*t,BG_T[1]+(BG_B[1]-BG_T[1])*t,BG_T[2]+(BG_B[2]-BG_T[2])*t,255];}
      else col=[s.c[0],s.c[1],s.c[2],255];
     }
    }
    if(col){r+=col[0];g+=col[1];b+=col[2];a+=255;}
   }
   const n=ss*ss,o=(py*size+px)*4;
   const cov=a/n;
   buf[o]=Math.round(r/n);buf[o+1]=Math.round(g/n);buf[o+2]=Math.round(b/n);buf[o+3]=Math.round(cov);
   if(cov>0&&cov<255){const f=255/cov;buf[o]=Math.min(255,Math.round(buf[o]*f/Math.max(1,cov/n)* (cov/n)));}
  }
 }
 return png(size,size,buf);
}
await fs.mkdir(OUT,{recursive:true});
for(const [size,ss] of [[32,4],[180,3],[192,3]]){
 const b=render(size,ss);
 await fs.writeFile(OUT+'/polesia-team-'+size+'.png',b);
 console.log('OK   polesia-team-'+size+'.png · '+Math.round(b.length/1024)+' КБ');
}
console.log('OK   polesia-team.svg — векторная эмблема команды');
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='tools/build-home.mjs';
let s=fs.readFileSync(f,'utf8');
const oldA='<link rel="icon" href="/assets/polesie-emblem.svg" type="image/svg+xml" sizes="any"><link rel="apple-touch-icon" href="/assets/polesie-emblem.svg"><link rel="alternate icon" href="/assets/icon.svg">';
const oldB='<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg">';
const NEW='<link rel="icon" href="/assets/polesia-team.svg" type="image/svg+xml" sizes="any">'
 +'<link rel="icon" href="/assets/polesia-team-32.png" type="image/png" sizes="32x32">'
 +'<link rel="icon" href="/assets/polesia-team-192.png" type="image/png" sizes="192x192">'
 +'<link rel="apple-touch-icon" href="/assets/polesia-team-180.png">'
 +'<link rel="alternate icon" href="/assets/icon.svg">';
if(s.includes('polesia-team.svg')) console.log('• главная: эмблема команды уже подключена');
else if(s.includes(oldA)){s=s.replace(oldA,NEW);fs.writeFileSync(f,s);console.log('OK   главная: фавикон заменён на эмблему команды');}
else if(s.includes(oldB)){s=s.replace(oldB,NEW);fs.writeFileSync(f,s);console.log('OK   главная: фавикон заменён на эмблему команды');}
else{console.log('FAIL главная: блок иконок не найден');process.exit(1);}
NODEEOF

cat > tools/check-favicon.mjs <<'EOF'
const BASE=process.env.BASE||'http://localhost:8080';
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const home=await(await fetch(BASE+'/')).text();
ok(home.includes('href="/assets/polesia-team.svg" type="image/svg+xml"'),'главная: SVG-фавикон команды');
ok(home.includes('href="/assets/polesia-team-32.png"'),'главная: PNG 32×32');
ok(home.includes('href="/assets/polesia-team-192.png"'),'главная: PNG 192×192');
ok(home.includes('rel="apple-touch-icon" href="/assets/polesia-team-180.png"'),'главная: apple-touch-icon 180');
ok(!home.includes('polesie-emblem.svg'),'главная: прежняя эмблема снята с фавикона');
ok(home.includes('ОАО «ПОЛЕСЬЕ»'),'главная: фирменная шапка сохранена');
ok(home.includes('id="console"'),'главная: пульт крашения сохранён');
ok(!/ style="/.test(home),'главная: без inline-стилей (CSP)');
const svg=await fetch(BASE+'/assets/polesia-team.svg');
const st=await svg.text();
ok(svg.status===200&&st.includes('<svg'),'SVG отдаётся ('+st.length+' байт)');
ok((st.match(/<circle/g)||[]).length>=12,'SVG: три фигуры прорисованы');
ok(st.includes('#F0455C')||st.includes('scarf'),'SVG: красные галстуки');
for(const [f,dim] of [['polesia-team-32.png',32],['polesia-team-180.png',180],['polesia-team-192.png',192]]){
 const r=await fetch(BASE+'/assets/'+f);
 const b=Buffer.from(await r.arrayBuffer());
 const sig=b.subarray(0,8).toString('hex')==='89504e470d0a1a0a';
 const w=b.readUInt32BE(16),h=b.readUInt32BE(20);
 ok(r.status===200&&sig&&w===dim&&h===dim,f+' → '+r.status+' PNG '+w+'×'+h+' · '+Math.round(b.length/1024)+' КБ');
}
for(const p of ['/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin']){
 const r=await fetch(BASE+p);const t=await r.text();
 ok(r.status===200&&!/ style="/.test(t),p+' '+r.status+' без inline-стилей');
 ok(!t.includes('polesia-team'),p+' — фавикон не тронут');
 ok(t.includes('/assets/icon.svg'),p+' — прежняя иконка сохранена');
 ok(t.includes('class="cmdk"'),p+' — поиск доступен');
}
const man=await(await fetch(BASE+'/manifest.webmanifest')).text();
ok(man.includes('/assets/icon.svg'),'PWA-иконка сайта не изменена');
console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nФАВИКОН КОМАНДЫ УСТАНОВЛЕН: SVG + PNG 32/180/192, только на главной');
process.exit(bad?1:0);
EOF

node tools/favicon.mjs
node tools/check.mjs
node build.mjs
node tools/build-home.mjs
node tools/build-programs.mjs
node tools/build9.mjs
node tools/build-search.mjs
node tools/postbuild.mjs
node tools/verify.mjs

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
trap 'kill $SRV 2>/dev/null || true' EXIT
sleep 2

node tools/check-favicon.mjs
RES=$?
if [ -f tools/smoke.mjs ]; then node tools/smoke.mjs || RES=$?; fi

kill $SRV 2>/dev/null || true
trap - EXIT
echo ""
if [ "$RES" = "0" ]; then
  echo "=== ГОТОВО: фавикон — три фигуры в красных галстуках, только на главной ==="
else
  echo "=== ЕСТЬ ЗАМЕЧАНИЯ (код $RES) — пришлите строки FAIL выше ==="
fi
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Кэш браузера: ⓘ → Настройки сайта → Удалить данные (фавикон кэшируется отдельно)"
