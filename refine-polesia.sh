set -e
cd ~/chromateka-polesia
mkdir -p public/assets/fonts tools

cat > tools/fonts.mjs <<'EOF'
import fs from 'node:fs/promises';
const DIR='public/assets/fonts';
const CY='U+0301,U+0400-045F,U+0490-0491,U+04B0-04B1,U+2116';
const LA='U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+2074,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD';
const FAM=[
 {slug:'oswald',fam:'Chroma Display',weight:'200 700',static:false,ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/oswald/Oswald%5Bwght%5D.ttf'},
 {slug:'golos-text',fam:'Chroma Text',weight:'400 900',static:false,ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/golostext/GolosText%5Bwght%5D.ttf'},
 {slug:'jetbrains-mono',fam:'Chroma Mono',weight:'100 800',static:false,ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf'},
 {slug:'pt-serif',fam:'Chroma Serif',weight:'400',static:true,ttf:''}
];
await fs.mkdir(DIR,{recursive:true});
async function grab(urls,path,min){
 try{if((await fs.stat(path)).size>min)return true;}catch{}
 for(const u of urls){
  if(!u)continue;
  try{const r=await fetch(u,{signal:AbortSignal.timeout(20000),redirect:'follow'});
   if(!r.ok)continue;const b=Buffer.from(await r.arrayBuffer());
   if(b.length>min){await fs.writeFile(path,b);return true;}
  }catch{}
 }
 return false;
}
const faces=[];let ok=0,preload='';
for(const f of FAM){
 let any=false;
 for(const [sub,range] of [['cyrillic',CY],['latin',LA]]){
  const file=f.slug+'-'+sub+'.woff2',path=DIR+'/'+file;
  const base='https://cdn.jsdelivr.net/fontsource/fonts/'+f.slug+'@latest/'+sub;
  const urls=f.static?[base+'-400-normal.woff2',base+'-700-normal.woff2']:[base+'-wght-normal.woff2',base+'-500-normal.woff2',base+'-400-normal.woff2'];
  if(await grab(urls,path,2500)){
   ok++;any=true;
   faces.push("@font-face{font-family:'"+f.fam+"';src:url('/assets/fonts/"+file+"') format('woff2');font-weight:"+f.weight+";font-style:normal;font-display:swap;unicode-range:"+range+";}");
   if(f.slug==='golos-text'&&sub==='cyrillic')preload=file;
   console.log('OK   '+f.fam+' · '+sub+' · '+Math.round((await fs.stat(path)).size/1024)+' КБ');
  }
 }
 if(!any&&f.ttf){
  const path=DIR+'/'+f.slug+'.ttf';
  if(await grab([f.ttf],path,20000)){ok++;faces.push("@font-face{font-family:'"+f.fam+"';src:url('/assets/fonts/"+f.slug+".ttf') format('truetype-variations');font-weight:"+f.weight+";font-style:normal;font-display:swap;}");
   console.log('OK   '+f.fam+' · полный TTF (запасной источник)');}
 }
 if(!any&&!f.ttf)console.log('• '+f.fam+' недоступен — работает системный запасной стек');
}
await fs.writeFile('public/assets/fonts.css',"/* Chromateka Polesia — собственная типографика: Golos Text + Oswald + JetBrains Mono + PT Serif (Cyrillic, self-hosted) */\n"+faces.join('\n')+'\n','utf8');
await fs.writeFile('public/assets/fonts.preload.txt',preload||'oswald-cyrillic.woff2','utf8');
console.log('fonts.css: '+ok+' файлов шрифтов подключено');
EOF

cat > public/assets/app.css <<'EOF'
/* ==========================================================================
   CHROMATEKA POLESIA · единая таблица стилей (консолидирована, без дублей)
   Ключевые улучшения:
   1. Палитра «Полесье»: болотно-сосновая доминанта, клюква, мёд, мох, лён —
     токены сохранены по именам, поэтому весь JS и studio/hero/palette работают.
   2. Благородная кириллическая пара: Golos Text (текст) + Oswald (дисплей),
     JetBrains Mono (данные), PT Serif (лид) — self-hosted, CSP не нарушается.
   3. Производительность: фон вынесен в фиксированный слой вместо
     background-attachment:fixed, blur снижен на мобильных, content-visibility.
   4. Микро-взаимодействия: отклик нажатия, подсветка фокуса, живые плитки,
     плавные подчёркивания, аккуратные скроллбары в палитре проекта.
   5. Гармонизация графиков: цвета SVG и легенд переопределяются из токенов,
     без единой правки JavaScript.
   ========================================================================== */

/* --- 1. Токены ------------------------------------------------------------ */
:root{
  --indigo:#14453D; --deep:#0E2A26; --turq:#1FA98F; --madder:#C42B45; --amber:#E3A21A;
  --acid:#8FBF3F; --elec:#2E7FD4; --magenta:#B03A8C; --slate:#5C7A72;
  --ok:#3FA86A; --warn:#E3A21A; --danger:#D63A4E; --info:#2E7FD4;
  --bg:#071411; --bg2:#0C201C; --surface:#123029; --surface2:#0E2620; --overlay:#17392F;
  --line:#2A5348; --line-soft:#1E4038;
  --txt:#EAF4EF; --dim:#A9C4BB; --faint:#7C9A91;
  --paper:#FAF6EC; --paper2:#F0E9DA; --paper-edge:#E2D9C6; --ink:#1A1712; --ink-soft:#4C463B;
  --scrim:rgba(4,14,12,.74);
  --brand-fire:#E23A4E; --brand-ember:#F0762C; --brand-gold:#F2C14E;
  --r-sm:8px; --r:12px; --r-lg:16px; --pill:999px;
  --s1:4px; --s2:8px; --s3:12px; --s4:16px; --s5:24px; --s6:32px; --s7:48px;
  --e1:0 1px 2px rgba(0,0,0,.42); --e2:0 10px 28px rgba(0,0,0,.46); --e3:0 26px 64px rgba(0,0,0,.56);
  --tf:.14s; --t:.22s; --ease:cubic-bezier(.2,.7,.2,1);
  --font-display:'Chroma Display',Oswald,"Roboto Condensed","Arial Narrow",system-ui,sans-serif;
  --font-body:'Chroma Text','Golos Text',Manrope,system-ui,"Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif;
  --font-mono:'Chroma Mono','JetBrains Mono',ui-monospace,"Roboto Mono",Menlo,Consolas,monospace;
  --font-serif:'Chroma Serif','PT Serif',"Noto Serif",Georgia,"Times New Roman",serif;
  --font-brand:'Chroma Text','Golos Text','Chroma Display',system-ui,sans-serif;
  --rowpad:8px; --ui-scale:100%;
  font-optical-sizing:auto;
}

/* --- 2. База -------------------------------------------------------------- */
*{box-sizing:border-box}
html{scroll-behavior:smooth;scroll-padding-top:104px}
body{margin:0;background:var(--bg);color:var(--txt);font:16px/1.6 var(--font-body);-webkit-text-size-adjust:100%;position:relative}
body::before{content:"";position:fixed;inset:0;z-index:-2;pointer-events:none;
  background:
    radial-gradient(1100px 640px at 4% -12%,#17564A 0%,transparent 60%),
    radial-gradient(860px 540px at 98% 0%,#1FA98F26 0%,transparent 58%),
    radial-gradient(900px 720px at 62% 114%,#C42B4520 0%,transparent 62%),
    linear-gradient(168deg,#071411 0%,#0C201C 58%,#050F0D 100%)}
body::after{content:"";position:fixed;inset:0;z-index:-1;pointer-events:none;opacity:.05;
  background-image:url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='150' height='150'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='2'/></filter><rect width='150' height='150' filter='url(%23n)'/></svg>")}
::selection{background:var(--turq);color:#04211C}
*{scrollbar-width:thin;scrollbar-color:var(--turq) #081915}
::-webkit-scrollbar{width:11px;height:11px}
::-webkit-scrollbar-track{background:#081915}
::-webkit-scrollbar-thumb{background:linear-gradient(180deg,var(--turq),var(--indigo));border-radius:8px;border:2px solid #081915}
::-webkit-scrollbar-thumb:hover{background:linear-gradient(180deg,var(--amber),var(--madder))}
::-webkit-scrollbar-corner{background:#081915}
:focus-visible{outline:2px solid var(--brand-gold);outline-offset:2px;border-radius:4px}
a{color:var(--turq);text-underline-offset:3px;text-decoration-thickness:1px;transition:color var(--tf)}
a:hover{color:var(--amber)}
img,svg{max-width:100%}
p,li{text-wrap:pretty}
code,kbd,samp,.code{font-family:var(--font-mono)}
blockquote{font-family:var(--font-serif);font-style:italic}

/* --- 3. Шапка ------------------------------------------------------------- */
.skip{position:absolute;left:-9999px;top:0;z-index:100;background:var(--brand-gold);color:#14100A;padding:10px 14px;border-radius:0 0 var(--r-sm) 0;font-weight:700}
.skip:focus{left:0}
.progress{position:fixed;top:0;left:0;height:2px;width:0;z-index:60;background:linear-gradient(90deg,var(--turq),var(--amber),var(--madder));transition:width .1s linear}
header{position:sticky;top:0;z-index:40;display:flex;flex-wrap:wrap;align-items:center;gap:var(--s3);
  padding:10px 16px;background:rgba(8,25,21,.93);backdrop-filter:blur(8px);border-bottom:1px solid var(--line)}
header::after{content:"";position:absolute;left:0;right:0;bottom:-1px;height:1px;
  background:linear-gradient(90deg,transparent,rgba(226,58,78,.5) 16%,rgba(242,193,78,.5) 50%,rgba(31,169,143,.5) 84%,transparent)}
.brand{display:flex;align-items:center;gap:11px;flex:0 0 auto;min-width:0;color:var(--brand-gold)}
.brand svg,.brand .mark{width:30px;height:30px;flex:0 0 auto;color:var(--brand-fire);filter:drop-shadow(0 2px 10px rgba(226,58,78,.4))}
.brand-tx{display:flex;flex-direction:column;justify-content:center;min-width:0;line-height:1.04}
.brand-tx b{font-family:var(--font-brand);font-weight:800;font-size:19px;letter-spacing:.05em;text-transform:uppercase;
  color:var(--brand-fire);white-space:nowrap;text-shadow:0 1px 14px rgba(226,58,78,.28)}
@supports ((-webkit-background-clip:text) or (background-clip:text)){
  .brand-tx b{background-image:linear-gradient(96deg,var(--brand-fire) 0%,var(--brand-ember) 44%,var(--brand-gold) 100%);
    -webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent;color:transparent;
    text-shadow:none;filter:drop-shadow(0 1px 9px rgba(226,58,78,.36))}
}
.brand-tx i{font-style:normal;font-family:var(--font-mono);font-weight:600;font-size:9.5px;letter-spacing:.17em;
  text-transform:uppercase;color:var(--brand-gold);margin-top:4px;white-space:nowrap;opacity:.94}
.brand-tx i::before{content:"";display:inline-block;width:14px;height:2px;margin-right:7px;vertical-align:3px;
  background:linear-gradient(90deg,var(--brand-fire),var(--brand-gold));border-radius:2px}
header nav{display:flex;gap:2px;overflow-x:auto;max-width:100%;margin-left:0;scrollbar-width:none;
  -webkit-mask-image:linear-gradient(90deg,transparent 0,#000 14px,#000 calc(100% - 22px),transparent 100%);
  mask-image:linear-gradient(90deg,transparent 0,#000 14px,#000 calc(100% - 22px),transparent 100%)}
header nav::-webkit-scrollbar{display:none}
header nav a{flex:0 0 auto;white-space:nowrap;font-family:var(--font-display);font-size:14.5px;font-weight:500;letter-spacing:.05em;
  color:var(--dim);text-decoration:none;padding:8px 12px;border-radius:var(--r-sm);transition:color var(--tf),background var(--tf)}
header nav a:hover{color:#fff;background:#ffffff12}
header nav a[aria-current]{color:#fff;background:#ffffff1f;box-shadow:inset 0 -2px 0 var(--brand-gold)}
header .cmdk{margin-left:auto}

/* --- 4. Каркас и типографика ---------------------------------------------- */
main{max-width:1120px;margin:0 auto;padding:var(--s5) var(--s4) 132px}
.hero{padding:var(--s3) 0 var(--s2)}
h1,h2,h3{font-family:var(--font-display);font-weight:600;font-optical-sizing:auto;font-synthesis-weight:none}
h1{font-size:clamp(28px,4.6vw,44px);line-height:1.07;letter-spacing:-.008em;margin:.2em 0 .35em;color:#fff;text-wrap:balance}
h2{font-size:clamp(19px,2.4vw,24px);color:var(--amber);letter-spacing:.012em;margin:var(--s6) 0 var(--s3);
  padding-bottom:8px;border-bottom:1px solid var(--line-soft);position:relative;scroll-margin-top:126px;text-wrap:balance}
h2::after{content:"";position:absolute;left:0;bottom:-1px;width:64px;height:2px;background:linear-gradient(90deg,var(--turq),var(--amber))}
h3{font-size:17px;color:#fff;margin:var(--s4) 0 var(--s2);letter-spacing:.014em}
.kicker{display:block;font-family:var(--font-mono);font-size:11px;letter-spacing:.2em;text-transform:uppercase;color:var(--turq);font-weight:600}
.lead{font-family:var(--font-serif);font-size:17.5px;line-height:1.7;color:var(--txt);max-width:74ch}
.meta{color:var(--dim);font-size:14px;margin:2px 0 var(--s3)}
.muted{color:var(--dim);font-size:12.5px}
.note{font-size:13.5px;color:var(--dim);border-left:3px solid var(--turq);padding:8px 0 8px 14px;margin:var(--s4) 0;
  background:linear-gradient(90deg,#1FA98F14,transparent)}
.hintbox{background:#1FA98F1A;border:1px solid #1FA98F55;border-radius:var(--r);padding:12px 14px;font-size:13.5px;margin:var(--s3) 0}
.calcbox{background:#E3A21A1A;border:1px solid #E3A21A55;border-radius:var(--r);padding:12px 14px;font-size:13.5px;margin:var(--s3) 0}
.calcbox b{color:var(--amber)}
.scrollhint{font-size:12px;color:var(--faint);margin:6px 0 var(--s4)}

/* --- 5. Сетки, карточки, плитки ------------------------------------------- */
.grid{display:grid;gap:var(--s3);grid-template-columns:repeat(auto-fit,minmax(232px,1fr))}
.grid2{display:grid;gap:var(--s3);grid-template-columns:repeat(auto-fit,minmax(200px,1fr))}
.split{display:grid;gap:var(--s4);grid-template-columns:repeat(auto-fit,minmax(300px,1fr));align-items:start}
.card{display:flex;flex-direction:column;gap:8px;min-height:158px;padding:var(--s4);
  background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r-lg);
  box-shadow:var(--e1);transition:transform var(--t) var(--ease),border-color var(--t),box-shadow var(--t)}
.card:hover{transform:translateY(-2px);border-color:var(--turq);box-shadow:var(--e2)}
.card h3{margin:0 0 6px}
.card h3 a{color:#fff;text-decoration:none}
.card h3 a:hover{color:var(--amber)}
.card p{margin:0;flex:1;color:var(--dim);font-size:14px}
.card .cta{margin-top:auto;padding-top:10px;border-top:1px solid var(--line-soft)}
.card .cta a{color:var(--turq);font-size:13.5px;font-weight:700;text-decoration:none;font-family:var(--font-display);letter-spacing:.04em}
.cta{margin:var(--s4) 0 0;display:flex;gap:10px;flex-wrap:wrap;align-items:center}
.row{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:var(--s3) 0}
.row.tight{margin:0;gap:6px}
.stats{display:grid;gap:10px;grid-template-columns:repeat(auto-fit,minmax(146px,1fr));margin:var(--s5) 0}
.stats div{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r);padding:14px;text-align:center}
.stats b{display:block;font-family:var(--font-display);font-size:30px;line-height:1.1;color:var(--amber);font-variant-numeric:tabular-nums lining-nums}
.stats span{font-size:12px;color:var(--dim)}
.metrics{display:grid;gap:12px;grid-template-columns:repeat(auto-fit,minmax(158px,1fr));margin:var(--s5) 0 var(--s6)}
.metric{position:relative;overflow:hidden;display:flex;flex-direction:column;gap:2px;min-width:0;min-height:112px;
  padding:16px 14px 14px;border:1px solid var(--line);border-radius:var(--r);
  background:linear-gradient(160deg,var(--surface),var(--surface2));box-shadow:var(--e1);transition:border-color var(--t),transform var(--t)}
.metric:hover{border-color:var(--mc,var(--turq));transform:translateY(-2px)}
.metric::before{content:"";position:absolute;left:0;right:0;top:0;height:3px;background:var(--mc,var(--turq))}
.metric.m1{--mc:var(--turq)}.metric.m2{--mc:var(--amber)}.metric.m3{--mc:var(--madder)}.metric.m4{--mc:var(--acid)}.metric.m5{--mc:var(--elec)}
.metric-k{font-family:var(--font-mono);font-size:10.5px;letter-spacing:.16em;text-transform:uppercase;color:var(--faint);font-weight:600;white-space:normal;overflow-wrap:anywhere}
.metric b{font-family:var(--font-display);font-size:34px;line-height:1.05;color:#fff;font-variant-numeric:tabular-nums lining-nums;margin:2px 0 0;font-weight:600}
.metric-s{font-size:12px;color:var(--dim);line-height:1.35;margin-top:auto;white-space:normal;overflow-wrap:anywhere;hyphens:auto}
.tiles{display:grid;gap:14px;grid-template-columns:repeat(auto-fit,minmax(272px,1fr));margin:var(--s3) 0 var(--s5);
  overflow:visible;-webkit-mask-image:none;mask-image:none;align-items:stretch}
.tile{position:relative;overflow:hidden;display:flex;flex-direction:column;gap:9px;min-width:0;min-height:206px;padding:18px;
  border:1px solid var(--line);border-radius:var(--r-lg);text-decoration:none;color:var(--txt);white-space:normal;
  font-family:var(--font-body);letter-spacing:0;background:linear-gradient(158deg,var(--surface) 0%,var(--surface2) 100%);
  box-shadow:var(--e1);transition:transform var(--t) var(--ease),border-color var(--t),box-shadow var(--t),background var(--t)}
.tile::before{content:"";position:absolute;left:0;top:0;bottom:0;width:3px;background:var(--tc,var(--turq));opacity:.75;transition:opacity var(--t)}
.tile.t1{--tc:var(--turq)}.tile.t2{--tc:var(--amber)}.tile.t3{--tc:var(--madder)}.tile.t4{--tc:var(--acid)}
.tile.t5{--tc:var(--elec)}.tile.t6{--tc:var(--magenta)}.tile.t7{--tc:var(--slate)}.tile.t8{--tc:var(--danger)}
.tile:hover,.tile:focus-visible{transform:translateY(-3px);border-color:var(--tc,var(--turq));box-shadow:var(--e2);
  background:linear-gradient(158deg,#17392F 0%,#102B24 100%);color:var(--txt)}
.tile:hover::before,.tile:focus-visible::before{opacity:1}
.tile-top{display:flex;align-items:center;justify-content:space-between;gap:10px;min-width:0}
.tile-ic{display:inline-flex;align-items:center;justify-content:center;width:38px;height:38px;border-radius:11px;
  color:var(--tc,var(--turq));background:#ffffff0d;border:1px solid var(--line-soft);transition:background var(--t),transform var(--t)}
.tile:hover .tile-ic{background:#ffffff16;transform:scale(1.05)}
.tile-ic svg{width:21px;height:21px}
.tile-ix{font-family:var(--font-mono);font-size:11px;letter-spacing:.12em;color:var(--faint);font-weight:600}
.tile-title{font-family:var(--font-display);font-size:19px;font-weight:600;letter-spacing:.014em;color:#fff;line-height:1.2;
  white-space:normal;overflow-wrap:anywhere;hyphens:auto}
.tile-desc{display:block;min-width:0;flex:1;white-space:normal;overflow-wrap:anywhere;hyphens:auto;
  font-family:var(--font-body);font-size:13.5px;line-height:1.58;letter-spacing:0;color:var(--dim)}
.tile-foot{display:flex;flex-wrap:wrap;row-gap:6px;align-items:center;justify-content:space-between;gap:10px;min-width:0;
  margin-top:auto;padding-top:11px;border-top:1px solid var(--line-soft)}
.tile-meta{font-family:var(--font-mono);font-size:10.5px;letter-spacing:.1em;text-transform:uppercase;color:var(--faint);white-space:normal;overflow-wrap:anywhere}
.tile-go{display:inline-flex;align-items:center;gap:6px;flex:0 0 auto;white-space:nowrap;
  font-family:var(--font-display);font-size:13.5px;font-weight:600;letter-spacing:.05em;color:var(--tc,var(--turq))}
.tile-go svg{width:15px;height:15px;transition:transform var(--t) var(--ease)}
.tile:hover .tile-go svg,.tile:focus-visible .tile-go svg{transform:translateX(4px)}
.protocol{list-style:none;counter-reset:pr;padding:0;margin:var(--s3) 0 var(--s5);display:grid;gap:8px}
.protocol li{counter-increment:pr;position:relative;padding:13px 16px 13px 56px;border:1px solid var(--line-soft);
  border-radius:var(--r);background:#ffffff08;font-size:14.5px;line-height:1.55;overflow-wrap:anywhere;hyphens:auto;
  transition:border-color var(--tf),background var(--tf)}
.protocol li:hover{border-color:var(--turq);background:#1FA98F12}
.protocol li::before{content:counter(pr,decimal-leading-zero);position:absolute;left:16px;top:13px;
  font-family:var(--font-mono);font-size:12px;font-weight:700;color:var(--turq);letter-spacing:.06em}
.machine{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r-lg);
  padding:var(--s4);margin:var(--s3) 0;content-visibility:auto;contain-intrinsic-size:auto 420px}
.machine h2{margin-top:0;border:0;padding:0}
.machine h2::after{display:none}
.toc{display:flex;flex-wrap:wrap;gap:6px;margin:var(--s3) 0 var(--s5);padding:12px;background:var(--surface);
  border:1px solid var(--line);border-radius:var(--r);overflow:visible;-webkit-mask-image:none;mask-image:none}
.toc a{font-size:13px;text-decoration:none;color:var(--dim);border:1px solid var(--line);border-radius:var(--pill);padding:6px 13px;transition:all var(--tf)}
.toc a:hover{color:#fff;border-color:var(--turq)}
.toc a.on{color:#fff;border-color:var(--turq);background:#1FA98F1F}
.rules{padding-left:20px}
.rules li{margin:8px 0}
.panelbox{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r-lg);
  padding:var(--s4);margin:var(--s3) 0;max-width:560px}

/* --- 6. Кнопки и формы ---------------------------------------------------- */
.btn{display:inline-flex;align-items:center;justify-content:center;gap:8px;text-decoration:none;border:0;border-radius:var(--r-sm);
  padding:11px 18px;font:inherit;font-family:var(--font-display);font-weight:600;letter-spacing:.06em;cursor:pointer;
  background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff;box-shadow:0 4px 16px #1FA98F33;
  transition:transform var(--tf),filter var(--tf),box-shadow var(--tf)}
.btn:hover{filter:brightness(1.12);transform:translateY(-1px);box-shadow:0 8px 22px #1FA98F44}
.btn:active{transform:translateY(0) scale(.985);filter:brightness(.98)}
.btn.ghost{background:transparent;border:1px solid var(--line);color:var(--txt);box-shadow:none}
.btn.ghost:hover{border-color:var(--turq);background:#1FA98F14}
.btn.sm{padding:7px 12px;font-size:13px;border-radius:7px}
.btn.danger{background:linear-gradient(120deg,#8E1F2C,var(--danger))}
.link{background:none;border:0;padding:0;color:var(--turq);font:inherit;font-weight:700;cursor:pointer}
.link:hover{color:var(--amber);text-decoration:underline}
label{display:block;font-size:12.5px;color:var(--dim);margin:10px 0 5px;font-weight:600}
input,select,textarea{width:100%;min-width:0;padding:10px 12px;border-radius:var(--r-sm);border:1px solid var(--line);
  background:#081915;color:var(--txt);font:inherit;transition:border-color var(--tf),box-shadow var(--tf)}
input:focus,select:focus,textarea:focus{border-color:var(--turq);outline:none;box-shadow:0 0 0 3px #1FA98F26}
textarea{min-height:120px;font-family:var(--font-mono);font-size:12.5px}
.err{color:#FFA8B4;font-weight:700;min-height:1.2em}

/* --- 7. Таблицы ----------------------------------------------------------- */
.tablewrap{position:relative;overflow-x:auto;border:1px solid var(--line);border-radius:var(--r);background:var(--paper);
  box-shadow:var(--e1);-webkit-overflow-scrolling:touch}
table{border-collapse:collapse;width:100%;background:var(--paper);color:var(--ink);font-size:14px;font-variant-numeric:tabular-nums}
table.wide{min-width:640px}
caption{caption-side:top;text-align:left;font-size:12.5px;color:var(--ink-soft);padding:10px 12px 6px;background:var(--paper)}
th,td{border:1px solid #0000001f;padding:9px 11px;text-align:left;vertical-align:top}
thead th{background:var(--paper2);position:sticky;top:0;z-index:2;font-family:var(--font-display);font-weight:600;
  letter-spacing:.03em;font-size:13.5px;box-shadow:0 1px 0 #00000022}
tbody tr:nth-child(even){background:#F5F0E3}
tbody tr:hover{background:#EDE6D6}
.empty{color:#6B6459;font-style:italic;text-align:center;padding:18px 8px}
.steps-t td:first-child,.steps-t th:first-child{position:sticky;left:0;z-index:3;background:var(--paper);font-weight:700}
.steps-t thead th:first-child{z-index:4;background:var(--paper2)}
.steps-t tbody tr:nth-child(even) td:first-child{background:#F5F0E3}
.steps-t td:nth-child(2){min-width:150px}
.steps-t td:nth-child(3){min-width:190px}
.steps-t td:nth-child(4){min-width:200px;color:var(--ink-soft)}
.steps-t tbody tr[hidden]{display:none}

/* --- 8. Бейджи, статусы, графики ------------------------------------------ */
.badge{display:inline-block;border:1px solid var(--amber);color:var(--amber);border-radius:5px;font-size:11px;padding:1px 6px;margin-left:6px;font-weight:700}
.proj{background:#F1ECE0}
.tone,.st,.de,.sev{display:inline-block;border-radius:5px;padding:1px 8px;font-size:11.5px;font-weight:700;white-space:nowrap}
.t-light{background:#1FA98F22;color:#7FE3D0}.t-medium{background:#2E7FD422;color:#9FCBF5}
.t-dark{background:#B03A8C22;color:#F0A3DC}.t-black{background:#5C7A7233;color:#C9D8D2}
.s-ok{background:#3FA86A26;color:#8FE3AE;border:1px solid #3FA86A66}
.s-rework{background:#E3A21A26;color:#F5CD82;border:1px solid #E3A21A66}
.s-redye{background:#D63A4E26;color:#FFA8B4;border:1px solid #D63A4E66}
.s-run{background:#2E7FD426;color:#9FCBF5;border:1px solid #2E7FD466}
.de.good{background:#3FA86A26;color:#8FE3AE}.de.mid{background:#E3A21A26;color:#F5CD82}.de.bad{background:#D63A4E26;color:#FFA8B4}
.chart{width:100%;height:auto;display:block;background:linear-gradient(160deg,var(--surface),var(--surface2));
  border:1px solid var(--line);border-radius:var(--r);padding:8px;margin:var(--s3) 0}
.spark{width:90px;height:24px}
.legend{display:flex;flex-wrap:wrap;gap:10px;font-size:11.5px;color:var(--dim);margin:6px 0 var(--s4)}
.legend i{display:inline-block;width:10px;height:10px;border-radius:3px;margin-right:5px;vertical-align:-1px}
.hue-0,.legend .sw-rinse{background:var(--turq)}.hue-1,.legend .sw-heat{background:var(--amber)}
.hue-2,.legend .sw-dye{background:var(--madder)}.hue-3,.legend .sw-alk{background:var(--acid)}
.hue-4{background:var(--elec)}.hue-5,.legend .sw-soap{background:var(--magenta)}
.hue-6{background:var(--slate)}.hue-7{background:var(--danger)}
.kpis{display:grid;gap:10px;grid-template-columns:repeat(auto-fit,minmax(132px,1fr));margin:var(--s3) 0}
.kpi{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r);padding:12px}
.kpi b{display:block;font-family:var(--font-display);font-size:22px;font-weight:600;color:var(--amber);font-variant-numeric:tabular-nums}
.kpi span{font-size:11.5px;color:var(--dim)}
.kpi.err b{color:var(--danger)}.kpi.warn b{color:var(--warn)}.kpi.ok b{color:var(--ok)}

/* --- 9. Страница программ -------------------------------------------------- */
.prog-tools{max-width:none;margin:var(--s4) 0}
.prog-tools label{margin-top:0}
.prog-sec{margin:var(--s6) 0;padding-top:var(--s1);border-top:1px solid var(--line-soft);content-visibility:visible;contain-intrinsic-size:auto}
.prog-head{display:flex;gap:12px;align-items:flex-start;justify-content:space-between;flex-wrap:wrap}
.prog-head h2{margin:8px 0 6px}
.prog-toggle{flex:0 0 auto;margin-top:10px}
.prog-sec.collapsed .prog-body{display:none}
.prog-note{margin:8px 0}
.pcount{color:var(--turq);font-weight:700}

/* --- 10. Плавающие элементы и ассистент ------------------------------------ */
.totop{position:fixed;left:16px;bottom:88px;z-index:55;width:42px;height:42px;border-radius:50%;border:1px solid var(--line);
  background:var(--surface);color:var(--txt);cursor:pointer;font-size:17px;box-shadow:var(--e2);opacity:0;pointer-events:none;
  transition:opacity var(--t),transform var(--t),border-color var(--t)}
.totop.on{opacity:1;pointer-events:auto}
.totop:hover{border-color:var(--turq);transform:translateY(-2px)}
#agent{position:fixed;left:14px;bottom:14px;z-index:60;width:min(384px,calc(100vw - 28px));font-size:14px}
#agent .fab{display:flex;align-items:center;justify-content:center;gap:8px;border:0;border-radius:var(--pill);padding:0 18px;height:52px;
  background:linear-gradient(120deg,var(--brand-fire),var(--brand-gold));color:#fff;cursor:pointer;font-family:var(--font-display);
  font-size:15px;letter-spacing:.06em;font-weight:600;box-shadow:0 10px 28px #0009;transition:transform var(--tf),filter var(--tf)}
#agent .fab:hover{transform:translateY(-2px);filter:brightness(1.08)}
#agent .fab:active{transform:translateY(0) scale(.97)}
#agent .fab .fab-i{font-size:20px;line-height:1}
#agent .fab .fab-t{line-height:1}
#agent .panel{display:none;flex-direction:column;background:linear-gradient(170deg,#123029,#081915);border:1px solid var(--turq);
  border-radius:var(--r-lg);box-shadow:var(--e3);overflow:hidden;margin-bottom:10px;max-height:min(70vh,620px);
  transition:opacity .26s var(--ease),transform .26s var(--ease),display .26s allow-discrete;transition-behavior:allow-discrete}
#agent.open .panel{display:flex;animation:agIn .26s var(--ease)}
@keyframes agIn{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:none}}
@starting-style{#agent.open .panel{opacity:0;transform:translateY(14px)}}
#agent .ahead{display:flex;align-items:center;gap:10px;padding:12px 14px;border-bottom:1px solid var(--line);background:#0C201C}
#agent .dot{width:9px;height:9px;border-radius:50%;background:var(--ok);box-shadow:0 0 0 3px #3FA86A33;flex:0 0 auto}
#agent .ahead b{font-family:var(--font-display);letter-spacing:.06em;font-size:14.5px;color:#fff}
#agent .ahead .sub{font-size:11px;color:var(--faint);display:block;font-family:var(--font-body);letter-spacing:0}
#agent .ahead .sp{flex:1}
#agent .iact{background:transparent;border:1px solid var(--line);color:var(--dim);border-radius:7px;width:30px;height:30px;cursor:pointer;font-size:13px;flex:0 0 auto;transition:color var(--tf),border-color var(--tf)}
#agent .iact:hover{color:#fff;border-color:var(--turq)}
#agent .log{flex:1;overflow-y:auto;padding:14px;display:flex;flex-direction:column;gap:10px;min-height:180px}
#agent .msg{max-width:92%;padding:10px 12px;border-radius:12px;white-space:pre-wrap;word-break:break-word;line-height:1.55}
#agent .u{align-self:flex-end;background:linear-gradient(120deg,var(--indigo),#1B5A4E);border-bottom-right-radius:4px}
#agent .a{align-self:flex-start;background:#1FA98F14;border:1px solid #1FA98F44;border-left:3px solid var(--turq);border-bottom-left-radius:4px}
#agent .a.err{background:#D63A4E18;border-color:#D63A4E66;border-left-color:var(--danger)}
#agent .srcs{display:flex;flex-wrap:wrap;gap:6px;margin-top:8px}
#agent .srcs a{font-size:11.5px;text-decoration:none;color:var(--turq);border:1px solid #1FA98F55;border-radius:var(--pill);padding:3px 10px}
#agent .srcs a:hover{background:#1FA98F22;color:#fff}
#agent .mtool{display:flex;gap:6px;margin-top:8px}
#agent .mini{background:transparent;border:1px solid var(--line);color:var(--faint);border-radius:6px;padding:3px 9px;font-size:11px;cursor:pointer;font-family:var(--font-body)}
#agent .mini:hover{color:#fff;border-color:var(--turq)}
#agent .chips{display:flex;flex-wrap:wrap;gap:6px;padding:0 14px 12px}
#agent .chips button{background:#ffffff0d;border:1px solid var(--line);color:var(--dim);border-radius:var(--pill);padding:6px 12px;font:inherit;font-size:12px;cursor:pointer;text-align:left;transition:all var(--tf)}
#agent .chips button:hover{color:#fff;border-color:var(--amber);background:#E3A21A1A}
#agent form{display:flex;gap:8px;padding:12px;border-top:1px solid var(--line);background:#0C201C;align-items:flex-end}
#agent textarea{flex:1;min-height:42px;max-height:120px;resize:none;font-family:var(--font-body);font-size:14px;padding:11px 12px;line-height:1.4}
#agent .send{flex:0 0 auto;width:42px;height:42px;border-radius:var(--r-sm);border:0;background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff;cursor:pointer;font-size:16px}
#agent .send:disabled{opacity:.45;cursor:default}
#agent .hint{padding:0 14px 10px;font-size:10.5px;color:var(--faint)}
#agent .typing{display:inline-flex;gap:4px;align-items:center}
#agent .typing i{width:6px;height:6px;border-radius:50%;background:var(--turq);animation:blink 1.1s infinite}
#agent .typing i:nth-child(2){animation-delay:.18s}
#agent .typing i:nth-child(3){animation-delay:.36s}
@keyframes blink{0%,60%,100%{opacity:.25}30%{opacity:1}}

/* --- 11. Палитра поиска (дополнения к palette.css) ------------------------- */
.pl-sugs{display:flex;flex-wrap:wrap;gap:6px;padding:4px 10px 10px}
.pl-sug{border:1px solid var(--line);background:#ffffff0d;color:var(--dim);border-radius:var(--pill);padding:6px 12px;font:inherit;font-size:12px;cursor:pointer;transition:all var(--tf)}
.pl-sug:hover{color:#fff;border-color:var(--amber);background:#E3A21A1A}
body #palette .pl-box{background:linear-gradient(170deg,#123029,#081915);border-color:var(--turq)}
body #palette .pl-top,body #palette .pl-foot{background:#0C201C}
body #palette .pl-list::-webkit-scrollbar-track{background:#081915}
body #palette .pl-item:hover,body #palette .pl-item.on{background:#1FA98F1F;border-color:#1FA98F66}

/* --- 12. Гармонизация сторонних панелей (studio / hero) -------------------- */
body .studio-bg{background:
  radial-gradient(900px 620px at 8% -8%,#17564A 0%,transparent 62%),
  radial-gradient(760px 520px at 96% 4%,#1FA98F33 0%,transparent 60%),
  radial-gradient(820px 640px at 62% 108%,#C42B4526 0%,transparent 62%),
  linear-gradient(165deg,#071411,#0C201C 58%,#050F0D)}
body .stabs{background:linear-gradient(180deg,#071411F2,#071411CC)}
body .stabs button{background:var(--surface);color:var(--dim);border-color:var(--line)}
body .stabs button.on{background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff}
body .ctl{background:rgba(12,32,28,.94)}
body .ctl input[type=search],body .ctl select,body .ctl input[type=color]{background:#081915}
body #drawer{background:linear-gradient(170deg,#123029,#081915);border-left-color:var(--turq)}
body .kpi,body .chart,body .nt-card,body .kcard{background:linear-gradient(155deg,var(--surface),var(--surface2))}
body .kcol{background:#0E2620CC}
body .cnt{background:var(--surface)}
body .bulkbar{background:linear-gradient(120deg,var(--indigo),#1FA98F33);border-color:var(--turq)}
body .console{background:linear-gradient(158deg,#123029 0%,#0C201C 60%,#071411 100%)}
body .console::before{background:radial-gradient(680px 320px at 12% -12%,#1FA98F33,transparent 62%),radial-gradient(560px 300px at 92% 108%,#C42B452E,transparent 60%)}
body .console-head{background:#0C201CAA}
body .cx-panel{background:#071411AA}
body .cx-panel::-webkit-scrollbar-track{background:#081915}
body .cx-svg{background:linear-gradient(170deg,#0E2620,#071411)}
body .cx-cell{background:linear-gradient(155deg,var(--surface),var(--surface2))}
body .nt-view code{background:#081915}

/* --- 13. Гармонизация SVG-графиков без правок JS --------------------------- */
.chart [stroke="#e8a020"],.cx-svg [stroke="#e8a020"]{stroke:var(--amber)}
.chart [stroke="#c22f4c"],.cx-svg [stroke="#c22f4c"]{stroke:var(--madder)}
.chart [stroke="#7fb069"],.cx-svg [stroke="#7fb069"]{stroke:var(--acid)}
.chart [stroke="#1f6fb2"],.cx-svg [stroke="#1f6fb2"]{stroke:var(--elec)}
.chart [stroke="#b0348c"],.cx-svg [stroke="#b0348c"]{stroke:var(--magenta)}
.chart [stroke="#0e9aa7"],.cx-svg [stroke="#0e9aa7"]{stroke:var(--turq)}
.chart [stroke="#5a6b9e"],.cx-svg [stroke="#5a6b9e"]{stroke:var(--slate)}
.chart [stroke="#d33a52"],.cx-svg [stroke="#d33a52"]{stroke:var(--danger)}
.chart [fill="#e8a020"],.cx-svg [fill="#e8a020"]{fill:var(--amber)}
.chart [fill="#c22f4c"],.cx-svg [fill="#c22f4c"]{fill:var(--madder)}
.chart [fill="#7fb069"],.cx-svg [fill="#7fb069"]{fill:var(--acid)}
.chart [fill="#1f6fb2"],.cx-svg [fill="#1f6fb2"]{fill:var(--elec)}
.chart [fill="#b0348c"],.cx-svg [fill="#b0348c"]{fill:var(--magenta)}
.chart [fill="#0e9aa7"],.cx-svg [fill="#0e9aa7"]{fill:var(--turq)}
.chart [fill="#5a6b9e"],.cx-svg [fill="#5a6b9e"]{fill:var(--slate)}
.chart [fill="#d33a52"],.cx-svg [fill="#d33a52"]{fill:var(--danger)}
.chart [fill="#232d7a14"]{fill:var(--indigo);fill-opacity:.18}
.chart [fill="#8f97c9"]{fill:var(--faint)}
.chart [fill="#b9bfe4"]{fill:var(--dim)}
.chart [fill="#eef0ff"]{fill:var(--txt)}
.chart stop[stop-color="#232d7a"]{stop-color:var(--indigo)}
.chart stop[stop-color="#0e9aa7"]{stop-color:var(--turq)}
.chart stop[stop-color="#0e9aa755"]{stop-color:var(--turq);stop-opacity:.34}
.chart stop[stop-color="#0e9aa700"]{stop-color:var(--turq);stop-opacity:0}
.cx-svg stop[stop-color="#0e9aa744"]{stop-color:var(--turq);stop-opacity:.27}
.cx-svg stop[stop-color="#0e9aa700"]{stop-color:var(--turq);stop-opacity:0}
.cx-svg [fill="#8f97c9"]{fill:var(--faint)}
.cx-svg [fill="#eef0ff"]{fill:var(--txt)}
.legend i[data-bg="#e8a020"],.cx-legend i[data-bg="#e8a020"]{background:var(--amber)!important}
.legend i[data-bg="#c22f4c"],.cx-legend i[data-bg="#c22f4c"]{background:var(--madder)!important}
.legend i[data-bg="#7fb069"],.cx-legend i[data-bg="#7fb069"]{background:var(--acid)!important}
.legend i[data-bg="#1f6fb2"],.cx-legend i[data-bg="#1f6fb2"]{background:var(--elec)!important}
.legend i[data-bg="#b0348c"],.cx-legend i[data-bg="#b0348c"]{background:var(--magenta)!important}
.legend i[data-bg="#0e9aa7"],.cx-legend i[data-bg="#0e9aa7"]{background:var(--turq)!important}
.legend i[data-bg="#5a6b9e"],.cx-legend i[data-bg="#5a6b9e"]{background:var(--slate)!important}
.legend i[data-bg="#d33a52"],.cx-legend i[data-bg="#d33a52"]{background:var(--danger)!important}

/* --- 14. Появление и прогрессивные возможности ----------------------------- */
.reveal{opacity:0;transform:translateY(14px)}
.reveal.in{opacity:1;transform:none;transition:opacity .5s var(--ease),transform .5s var(--ease)}
@view-transition{navigation:auto}
::view-transition-old(root),::view-transition-new(root){animation-duration:.24s}
@supports (animation-timeline:scroll()){
  @media (prefers-reduced-motion:no-preference){
    header::after{animation:hdrHue linear both;animation-timeline:scroll(root block);animation-range:0% 100%}
    @keyframes hdrHue{from{filter:hue-rotate(0deg);opacity:.5}to{filter:hue-rotate(40deg);opacity:1}}
    .protocol li{animation:prIn linear both;animation-timeline:view();animation-range:entry 8% cover 26%}
    @keyframes prIn{from{opacity:.3;transform:translateX(-10px)}to{opacity:1;transform:none}}
  }
}
@supports selector(:has(*)){.tile:has(:focus-visible){border-color:var(--tc,var(--turq))}}

/* --- 15. Адаптив ---------------------------------------------------------- */
@media (max-width:1100px) and (min-width:861px){.tiles{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media (max-width:860px){
  html{scroll-padding-top:126px}
  header{padding:8px 12px;gap:8px;backdrop-filter:none;background:rgba(8,25,21,.98)}
  header .cmdk{order:2;margin-left:auto}
  header nav{order:3;width:100%}
  .brand{gap:9px}
  .brand svg,.brand .mark{width:26px;height:26px}
  .brand-tx b{font-size:16.5px;letter-spacing:.045em}
  .brand-tx i{font-size:8.4px;letter-spacing:.13em;margin-top:3px}
  .brand-tx i::before{width:10px;margin-right:5px}
  main{padding:var(--s4) 12px 150px}
  .lead{font-size:16.5px}
  .metrics{grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px}
  .metric{min-height:104px;padding:14px 12px 12px}
  .metric b{font-size:30px}
  .tiles{grid-template-columns:1fr;gap:12px}
  .tile{min-height:0;padding:16px;gap:8px}
  .tile-title{font-size:18px}
  .tile-desc{font-size:13.5px;line-height:1.6}
  .tile-foot{padding-top:10px}
  #agent{left:10px;right:10px;width:auto}
  #agent .panel{max-height:74vh;backdrop-filter:none}
  #agent .fab{width:52px;height:52px;padding:0;border-radius:50%;font-size:20px}
  #agent .fab .fab-t{display:none}
  .totop{left:auto;right:14px;bottom:80px}
}
@media (max-width:400px){
  .brand-tx b{font-size:15px}
  .brand-tx i{font-size:7.8px;letter-spacing:.1em}
}
@media (prefers-reduced-motion:reduce){
  *{animation:none!important;transition:none!important}
  html{scroll-behavior:auto}
  .reveal{opacity:1;transform:none}
}

/* --- 16. Печать ----------------------------------------------------------- */
@media print{
  header,footer,#agent,.totop,.progress,.toc,.prog-toggle,.skip,.cta,.cmdk,#palette,.prog-tools,.cx-panel,.views,.bulkbar,.stabs,.ctl,.spectral{display:none!important}
  body{background:#fff;color:#000}
  body::before,body::after{display:none}
  main{max-width:none;padding:0}
  .card,.machine,.panelbox,.stats div,.kpi,.metric,.tile,.console{background:#fff;border:1px solid #000;box-shadow:none;break-inside:avoid}
  h1,h2,h3,.kpi b,.stats b,.metric b,.tile-title,.brand-tx b{color:#000;-webkit-text-fill-color:#000;background:none;filter:none;text-shadow:none}
  .brand-tx i,.tile-desc,.tile-meta,.metric-s,.muted,.lead{color:#000}
  .chart,.cx-svg{background:#fff;border:1px solid #000}
  .tablewrap{border:1px solid #000;box-shadow:none;overflow:visible}
  table.wide{min-width:0}
  thead th,.steps-t td:first-child,.steps-t th:first-child{position:static}
  .prog-sec.collapsed .prog-body{display:block}
  .tiles,.metrics{display:block}
  .tile,.metric{margin-bottom:8px}
}
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts.fonts='node tools/fonts.mjs';
if(!j.scripts.build.includes('tools/fonts.mjs'))
  j.scripts.build='node tools/fonts.mjs && '+j.scripts.build;
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('OK   package.json: сборка начинается с типографики');
NODEEOF

cat > tools/smoke.mjs <<'EOF'
import fs from 'node:fs/promises';
const BASE=process.env.BASE||'http://localhost:8080';
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text(),buf:r};};
console.log('— типографика —');
const fc=(await get('/assets/fonts.css')).text;
ok((fc.match(/@font-face/g)||[]).length>=6,'@font-face правил: '+(fc.match(/@font-face/g)||[]).length);
ok(fc.includes('unicode-range'),'субсеты cyrillic/latin');
ok(fc.includes('Chroma Text'),'основной текстовый шрифт подключён');
for(const f of ['golos-text-cyrillic.woff2','oswald-cyrillic.woff2','jetbrains-mono-cyrillic.woff2']){
 const r=await fetch(BASE+'/assets/fonts/'+f);
 ok(r.status===200,f+' → '+r.status+(r.ok?' '+Math.round((await r.arrayBuffer()).byteLength/1024)+' КБ':''));
}
console.log('— палитра и стили —');
const css=(await get('/assets/app.css')).text;
for(const t of ['--turq:#1FA98F','--madder:#C42B45','--amber:#E3A21A','--acid:#8FBF3F','--paper:#FAF6EC','--font-brand','--rowpad','--ui-scale'])
 ok(css.includes(t),'токен '+t);
ok(!css.includes('background-attachment:fixed'),'фон без background-attachment:fixed');
ok(css.includes('body::before'),'фон вынесен в фиксированный слой');
ok(css.includes('header nav a{'),'правила навигации ограничены шапкой');
ok(css.includes('.prog-sec{')&&css.includes('content-visibility:visible'),'якоря программ не смещаются');
ok(css.includes('.chart [stroke="#0e9aa7"]'),'графики гармонизированы из токенов');
ok((css.match(/^\.tile\{/gm)||[]).length<=1,'нет дублей базового .tile');
ok((css.match(/^h3\{/gm)||[]).length<=1,'нет дублей h3');
console.log('— страницы —');
for(const p of ['/','/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin']){
 const r=await get(p);
 ok(r.status===200&&!/ style="/.test(r.text),p+' '+r.status+' без inline-стилей');
 ok(r.text.includes('ОАО «ПОЛЕСЬЕ»'),p+' — фирменная шапка');
 ok(r.text.includes('class="cmdk"'),p+' — поиск в шапке');
 ok(r.text.includes('/assets/fonts.css'),p+' — типографика подключена');
}
const home=(await get('/')).text;
ok(home.includes('id="console"'),'главная: пульт крашения');
ok(home.includes('polesie-emblem.svg'),'главная: фавикон-эмблема');
ok((home.match(/class="tile t/g)||[]).length===8,'главная: 8 плиток');
ok((home.match(/class="metric m/g)||[]).length===5,'главная: 5 метрик');
const prog=(await get('/programs')).text;
const want={p6:38,p10:46,p12:46,p9:52};let total=0;
for(const id of Object.keys(want)){
 const part=prog.split('<section class="prog-sec" id="'+id+'"')[1]||'';
 const n=(part.split('<section class="prog-sec"')[0].match(/data-step=/g)||[]).length;
 total+=n;ok(n===want[id],'programs '+id+': '+n+' шагов');
}
ok(total===182,'всего шагов: '+total);
console.log('— модули —');
const PD=await import('../public/assets/pdata.js');
const VA=await import('../public/assets/validate.js');
const ED=await import('../public/assets/editor.js');
for(const p of PD.PROGRAMS){
 const f=VA.validate(p,VA.DEFAULTS);
 console.log('     '+p.id+': '+p.steps.length+' шагов, '+f.length+' замечаний');
 if(['p6','p10','p9'].includes(p.id))ok(f.length===0,p.id+' — без замечаний');
}
const p9=PD.PROGRAMS.find(x=>x.id==='p9');
const ctx={ui:{q:''},sel:new Set(),cfg:VA.DEFAULTS,store:PD.PROGRAMS,catKind:'dyes',catSort:'name',noteTag:'',cmpIdx:1,
 calc:{tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},
 prog:()=>p9,findings:()=>VA.validate(p9,VA.DEFAULTS),selector:()=>'<select></select>'};
for(const [n,fn] of [['Редактор',()=>ED.renderEditor(ctx)],['Графики',()=>ED.renderGraphs(ctx)],['Калькулятор',()=>ED.renderCalc(ctx)+ED.calcOut(ctx.calc)]]){
 try{const o=fn();ok(typeof o==='string'&&o.length>400,n+' рендерится ('+o.length+' симв.)');}
 catch(e){bad++;console.log('FAIL '+n+': '+e.message);}
}
const files=await fs.readdir('public/assets');
ok(files.includes('app.css')&&files.includes('studio.css')&&files.includes('hero.css')&&files.includes('palette.css'),'все таблицы стилей на месте');
console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nВСЁ РАБОТАЕТ: палитра Полесья, кириллическая пара, пульт, программы, поиск');
process.exit(bad?1:0);
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts.smoke='node tools/smoke.mjs';
j.scripts.test='node tools/check.mjs && node tools/verify.mjs && node tools/smoke.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('OK   package.json: npm run smoke / npm run test');
NODEEOF

node tools/fonts.mjs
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

node tools/smoke.mjs
RES=$?

kill $SRV 2>/dev/null || true
trap - EXIT
echo ""
if [ "$RES" = "0" ]; then
  echo "=== ГОТОВО: палитра Полесья, Golos Text + Oswald, микро-анимации, без дублей ==="
else
  echo "=== ЕСТЬ ЗАМЕЧАНИЯ (код $RES) — пришлите строки FAIL выше ==="
fi
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Кэш браузера: ⓘ → Настройки сайта → Удалить данные"
