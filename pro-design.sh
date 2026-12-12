set -e
cd ~/chromateka-polesia

cat > public/assets/app.css <<'EOF'
/* Хроматека Полесья — дизайн-система: токены, типографика, компоненты */
:root{
--indigo:#232d7a;--deep:#141a4d;--turq:#0e9aa7;--madder:#c22f4c;--amber:#e8a020;
--acid:#7fb069;--elec:#1f6fb2;--magenta:#b0348c;--slate:#5a6b9e;
--ok:#2e9e5b;--warn:#e8a020;--danger:#d33a52;--info:#1f6fb2;
--bg:#0b0f2b;--bg2:#131a45;--surface:#1a2158;--surface2:#161d4d;--overlay:#232b6b;
--line:#39408a;--line-soft:#2a3170;
--txt:#eef0ff;--dim:#b9bfe4;--faint:#8f97c9;
--paper:#fbf8f1;--paper2:#f3eee2;--paper-edge:#e6dfd0;--ink:#171512;--ink-soft:#4a443c;
--scrim:rgba(6,9,26,.72);
--r-sm:8px;--r:12px;--r-lg:16px;--pill:999px;
--s1:4px;--s2:8px;--s3:12px;--s4:16px;--s5:24px;--s6:32px;--s7:48px;
--e1:0 1px 2px rgba(0,0,0,.40);--e2:0 10px 28px rgba(0,0,0,.45);--e3:0 26px 64px rgba(0,0,0,.55);
--tf:.14s;--t:.22s;--ease:cubic-bezier(.2,.7,.2,1);
--font-display:"Roboto Condensed","Arial Narrow","Liberation Sans Narrow",system-ui,sans-serif;
--font-body:system-ui,"Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif;
--font-mono:ui-monospace,"Roboto Mono",Menlo,Consolas,monospace;
--rowpad:8px;--ui-scale:100%;
}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;background:var(--bg);color:var(--txt);font:16px/1.6 var(--font-body);-webkit-text-size-adjust:100%;
 background-image:radial-gradient(1100px 620px at 6% -10%,#2a3590 0%,transparent 60%),radial-gradient(820px 520px at 98% 2%,#0e9aa726 0%,transparent 58%),radial-gradient(900px 700px at 60% 112%,#c22f4c1f 0%,transparent 62%);
 background-attachment:fixed}
::selection{background:var(--turq);color:#04202a}
*{scrollbar-width:thin;scrollbar-color:var(--turq) #0d1233}
::-webkit-scrollbar{width:11px;height:11px}
::-webkit-scrollbar-track{background:#0d1233}
::-webkit-scrollbar-thumb{background:linear-gradient(180deg,var(--turq),var(--indigo));border-radius:8px;border:2px solid #0d1233}
::-webkit-scrollbar-thumb:hover{background:linear-gradient(180deg,var(--amber),var(--madder))}
:focus-visible{outline:2px solid var(--amber);outline-offset:2px;border-radius:4px}
a{color:var(--turq);text-underline-offset:3px}
a:hover{color:var(--amber)}
img,svg{max-width:100%}
.skip{position:absolute;left:-9999px;top:0;z-index:100;background:var(--amber);color:#101010;padding:10px 14px;border-radius:0 0 var(--r-sm) 0;font-weight:700}
.skip:focus{left:0}
.progress{position:fixed;top:0;left:0;height:2px;width:0;z-index:60;background:linear-gradient(90deg,var(--turq),var(--amber),var(--madder));transition:width .1s linear}
header{position:sticky;top:0;z-index:40;display:flex;flex-wrap:wrap;align-items:center;gap:var(--s3);
 padding:10px 16px;background:rgba(13,18,51,.92);backdrop-filter:blur(10px);border-bottom:1px solid var(--line)}
.brand{display:flex;align-items:center;gap:10px;color:var(--amber);flex:0 0 auto}
.brand svg{width:28px;height:28px;flex:0 0 auto}
.brand b{font-family:var(--font-display);font-weight:700;font-size:17px;letter-spacing:.16em;color:#fff;text-transform:uppercase}
nav{display:flex;gap:2px;overflow-x:auto;max-width:100%;scrollbar-width:none;
 -webkit-mask-image:linear-gradient(90deg,transparent 0,#000 14px,#000 calc(100% - 22px),transparent 100%);
 mask-image:linear-gradient(90deg,transparent 0,#000 14px,#000 calc(100% - 22px),transparent 100%)}
nav::-webkit-scrollbar{display:none}
nav a{flex:0 0 auto;white-space:nowrap;font-family:var(--font-display);font-size:14.5px;letter-spacing:.05em;
 color:var(--dim);text-decoration:none;padding:8px 12px;border-radius:var(--r-sm);transition:color var(--tf),background var(--tf)}
nav a:hover{color:#fff;background:#ffffff12}
nav a[aria-current]{color:#fff;background:#ffffff1f;box-shadow:inset 0 -2px 0 var(--amber)}
main{max-width:1120px;margin:0 auto;padding:var(--s5) var(--s4) 80px}
.hero{padding:var(--s3) 0 var(--s2)}
h1,h2,h3{font-family:var(--font-display);font-weight:700;letter-spacing:.005em}
h1{font-size:clamp(28px,4.6vw,44px);line-height:1.08;margin:.2em 0 .35em;color:#fff}
h2{font-size:clamp(19px,2.4vw,24px);color:var(--amber);margin:var(--s6) 0 var(--s3);padding-bottom:8px;
 border-bottom:1px solid var(--line-soft);position:relative;scroll-margin-top:120px}
h2::after{content:"";position:absolute;left:0;bottom:-1px;width:64px;height:2px;background:linear-gradient(90deg,var(--turq),var(--amber))}
h3{font-size:17px;color:#fff;margin:var(--s4) 0 var(--s2)}
.kicker{display:block;font-family:var(--font-mono);font-size:11px;letter-spacing:.2em;text-transform:uppercase;color:var(--turq);font-weight:700}
.lead{font-size:17px;line-height:1.65;color:var(--txt);max-width:74ch}
.meta{color:var(--dim);font-size:14px;margin:2px 0 var(--s3)}
.muted{color:var(--dim);font-size:12.5px}
.note{font-size:13.5px;color:var(--dim);border-left:3px solid var(--turq);padding:8px 0 8px 14px;margin:var(--s4) 0;background:linear-gradient(90deg,#0e9aa712,transparent)}
.hintbox{background:#0e9aa71a;border:1px solid #0e9aa755;border-radius:var(--r);padding:12px 14px;font-size:13.5px;margin:var(--s3) 0}
.calcbox{background:#e8a0201a;border:1px solid #e8a02055;border-radius:var(--r);padding:12px 14px;font-size:13.5px;margin:var(--s3) 0}
.calcbox b{color:var(--amber)}
.scrollhint{font-size:12px;color:var(--faint);margin:6px 0 var(--s4)}
.grid{display:grid;gap:var(--s3);grid-template-columns:repeat(auto-fit,minmax(232px,1fr))}
.grid2{display:grid;gap:var(--s3);grid-template-columns:repeat(auto-fit,minmax(200px,1fr))}
.split{display:grid;gap:var(--s4);grid-template-columns:repeat(auto-fit,minmax(300px,1fr));align-items:start}
.card{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r-lg);padding:var(--s4);box-shadow:var(--e1);transition:transform var(--t) var(--ease),border-color var(--t),box-shadow var(--t)}
.card:hover{transform:translateY(-2px);border-color:var(--turq);box-shadow:var(--e2)}
.card h3{margin:0 0 6px}
.card h3 a{color:#fff;text-decoration:none}
.card h3 a:hover{color:var(--amber)}
.card p{margin:0;color:var(--dim);font-size:14px}
.card .cta a{color:var(--turq);font-size:13.5px;font-weight:700;text-decoration:none;font-family:var(--font-display);letter-spacing:.04em}
.cta{margin:var(--s4) 0 0;display:flex;gap:10px;flex-wrap:wrap;align-items:center}
.row{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:var(--s3) 0}
.row.tight{margin:0;gap:6px}
.stats{display:grid;gap:10px;grid-template-columns:repeat(auto-fit,minmax(146px,1fr));margin:var(--s5) 0}
.stats div{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r);padding:14px;text-align:center}
.stats b{display:block;font-family:var(--font-display);font-size:30px;line-height:1.1;color:var(--amber);font-variant-numeric:tabular-nums}
.stats span{font-size:12px;color:var(--dim)}
.btn{display:inline-flex;align-items:center;justify-content:center;gap:8px;text-decoration:none;border:0;border-radius:var(--r-sm);
 padding:11px 18px;font:inherit;font-weight:700;font-family:var(--font-display);letter-spacing:.04em;cursor:pointer;
 background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff;box-shadow:0 4px 16px #0e9aa733;transition:transform var(--tf),filter var(--tf),box-shadow var(--tf)}
.btn:hover{filter:brightness(1.12);transform:translateY(-1px);box-shadow:0 8px 22px #0e9aa744}
.btn:active{transform:none}
.btn.ghost{background:transparent;border:1px solid var(--line);color:var(--txt);box-shadow:none}
.btn.ghost:hover{border-color:var(--turq);background:#0e9aa714}
.btn.sm{padding:7px 12px;font-size:13px;border-radius:7px}
.btn.danger{background:linear-gradient(120deg,#8e1f30,var(--danger))}
.link{background:none;border:0;padding:0;color:var(--turq);font:inherit;font-weight:700;cursor:pointer}
.link:hover{color:var(--amber);text-decoration:underline}
.tablewrap{overflow-x:auto;border:1px solid var(--line);border-radius:var(--r);background:var(--paper);box-shadow:var(--e1);-webkit-overflow-scrolling:touch;position:relative}
table{border-collapse:collapse;width:100%;background:var(--paper);color:var(--ink);font-size:14px;font-variant-numeric:tabular-nums}
table.wide{min-width:640px}
caption{caption-side:top;text-align:left;font-size:12.5px;color:var(--ink-soft);padding:10px 12px 6px;background:var(--paper)}
th,td{border:1px solid #0000001f;padding:9px 11px;text-align:left;vertical-align:top}
thead th{background:var(--paper2);position:sticky;top:0;z-index:2;font-family:var(--font-display);letter-spacing:.03em;font-size:13.5px;box-shadow:0 1px 0 #00000022}
tbody tr:nth-child(even){background:#f6f2e8}
tbody tr:hover{background:#efe9db}
.empty{color:#6b6459;font-style:italic;text-align:center;padding:18px 8px}
.steps-t td:first-child,.steps-t th:first-child{position:sticky;left:0;z-index:3;background:var(--paper);font-weight:700}
.steps-t thead th:first-child{z-index:4;background:var(--paper2)}
.steps-t tbody tr:nth-child(even) td:first-child{background:#f6f2e8}
.steps-t td:nth-child(2){min-width:150px}
.steps-t td:nth-child(3){min-width:190px}
.steps-t td:nth-child(4){min-width:200px;color:var(--ink-soft)}
.steps-t tbody tr[hidden]{display:none}
.machine{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r-lg);padding:var(--s4);margin:var(--s3) 0}
.machine h2{margin-top:0;border:0;padding:0}
.machine h2::after{display:none}
.toc{display:flex;flex-wrap:wrap;gap:6px;margin:var(--s3) 0 var(--s5);padding:12px;background:var(--surface);border:1px solid var(--line);border-radius:var(--r)}
.toc a{font-size:13px;text-decoration:none;color:var(--dim);border:1px solid var(--line);border-radius:var(--pill);padding:6px 13px;transition:all var(--tf)}
.toc a:hover{color:#fff;border-color:var(--turq)}
.toc a.on{color:#fff;border-color:var(--turq);background:#0e9aa71f}
.rules{padding-left:20px}
.rules li{margin:8px 0}
.panelbox{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r-lg);padding:var(--s4);margin:var(--s3) 0;max-width:560px}
label{display:block;font-size:12.5px;color:var(--dim);margin:10px 0 5px;font-weight:600}
input,select,textarea{width:100%;min-width:0;padding:10px 12px;border-radius:var(--r-sm);border:1px solid var(--line);background:#0d1233;color:var(--txt);font:inherit;transition:border-color var(--tf)}
input:focus,select:focus,textarea:focus{border-color:var(--turq);outline:none}
textarea{min-height:120px;font-family:var(--font-mono);font-size:12.5px}
.err{color:#ff9aa8;font-weight:700;min-height:1.2em}
.badge{display:inline-block;border:1px solid var(--amber);color:var(--amber);border-radius:5px;font-size:11px;padding:1px 6px;margin-left:6px;font-weight:700}
.proj{background:#f1ece0}
.tone,.st,.de,.sev{display:inline-block;border-radius:5px;padding:1px 8px;font-size:11.5px;font-weight:700;white-space:nowrap}
.t-light{background:#0e9aa722;color:#7fe3ec}.t-medium{background:#1f6fb222;color:#9fd0f5}
.t-dark{background:#b0348c22;color:#f0a3dc}.t-black{background:#5a6b9e33;color:#c9d2f0}
.s-ok{background:#2e9e5b26;color:#7fd6a0;border:1px solid #2e9e5b66}
.s-rework{background:#e8a02026;color:#f3c76b;border:1px solid #e8a02066}
.s-redye{background:#d33a5226;color:#ff9aa8;border:1px solid #d33a5266}
.s-run{background:#1f6fb226;color:#8fc4f0;border:1px solid #1f6fb266}
.de.good{background:#2e9e5b26;color:#7fd6a0}.de.mid{background:#e8a02026;color:#f3c76b}.de.bad{background:#d33a5226;color:#ff9aa8}
.chart{width:100%;height:auto;display:block;background:linear-gradient(160deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r);padding:8px;margin:var(--s3) 0}
.spark{width:90px;height:24px}
.legend{display:flex;flex-wrap:wrap;gap:10px;font-size:11.5px;color:var(--dim);margin:6px 0 var(--s4)}
.legend i{display:inline-block;width:10px;height:10px;border-radius:3px;margin-right:5px;vertical-align:-1px}
.legend .sw-heat,.hue-1{background:#e8a020}.legend .sw-dye,.hue-2{background:#c22f4c}
.legend .sw-alk,.hue-3{background:#7fb069}.legend .sw-rinse,.hue-0{background:#0e9aa7}
.legend .sw-soap,.hue-5{background:#b0348c}.hue-4{background:#1f6fb2}.hue-6{background:#5a6b9e}.hue-7{background:#d33a52}
.kpis{display:grid;gap:10px;grid-template-columns:repeat(auto-fit,minmax(132px,1fr));margin:var(--s3) 0}
.kpi{background:linear-gradient(155deg,var(--surface),var(--surface2));border:1px solid var(--line);border-radius:var(--r);padding:12px}
.kpi b{display:block;font-family:var(--font-display);font-size:22px;color:var(--amber);font-variant-numeric:tabular-nums}
.kpi span{font-size:11.5px;color:var(--dim)}
.kpi.err b{color:var(--danger)}.kpi.warn b{color:var(--warn)}.kpi.ok b{color:var(--ok)}
.prog-tools{max-width:none;margin:var(--s4) 0}
.prog-tools label{margin-top:0}
.prog-sec{margin:var(--s6) 0;padding-top:var(--s1);border-top:1px solid var(--line-soft)}
.prog-head{display:flex;gap:12px;align-items:flex-start;justify-content:space-between;flex-wrap:wrap}
.prog-head h2{margin:8px 0 6px}
.prog-toggle{flex:0 0 auto;margin-top:10px}
.prog-sec.collapsed .prog-body{display:none}
.prog-note{margin:8px 0}
.pcount{color:var(--turq);font-weight:700}
footer{border-top:1px solid var(--line);padding:var(--s5) var(--s4) var(--s7);color:var(--dim);font-size:13px;text-align:center}
footer a{color:var(--turq)}
.totop{position:fixed;left:16px;bottom:88px;z-index:55;width:42px;height:42px;border-radius:50%;border:1px solid var(--line);
 background:var(--surface);color:var(--txt);cursor:pointer;font-size:17px;box-shadow:var(--e2);opacity:0;pointer-events:none;transition:opacity var(--t),transform var(--t)}
.totop.on{opacity:1;pointer-events:auto}
.totop:hover{border-color:var(--turq);transform:translateY(-2px)}
/* ИИ-ассистент */
#agent{position:fixed;left:14px;bottom:14px;z-index:60;width:min(384px,calc(100vw - 28px));font-size:14px}
#agent .fab{display:flex;align-items:center;justify-content:center;gap:8px;border:0;border-radius:var(--pill);
 padding:0 18px;height:52px;background:linear-gradient(120deg,var(--madder),var(--amber));color:#fff;cursor:pointer;
 font-family:var(--font-display);font-size:15px;letter-spacing:.06em;font-weight:700;box-shadow:0 10px 28px #0009;transition:transform var(--tf),filter var(--tf)}
#agent .fab:hover{transform:translateY(-2px);filter:brightness(1.08)}
#agent .panel{display:none;flex-direction:column;background:linear-gradient(170deg,#151c4b,#0d1233);border:1px solid var(--turq);
 border-radius:var(--r-lg);box-shadow:var(--e3);overflow:hidden;margin-bottom:10px;max-height:min(70vh,620px)}
#agent.open .panel{display:flex;animation:agIn .26s var(--ease)}
@keyframes agIn{from{opacity:0;transform:translateY(14px)}to{opacity:1;transform:none}}
#agent .ahead{display:flex;align-items:center;gap:10px;padding:12px 14px;border-bottom:1px solid var(--line);background:#10163f}
#agent .dot{width:9px;height:9px;border-radius:50%;background:var(--ok);box-shadow:0 0 0 3px #2e9e5b33;flex:0 0 auto}
#agent .ahead b{font-family:var(--font-display);letter-spacing:.06em;font-size:14.5px;color:#fff}
#agent .ahead .sub{font-size:11px;color:var(--faint);display:block;font-family:var(--font-body);letter-spacing:0}
#agent .ahead .sp{flex:1}
#agent .iact{background:transparent;border:1px solid var(--line);color:var(--dim);border-radius:7px;width:30px;height:30px;cursor:pointer;font-size:13px;flex:0 0 auto}
#agent .iact:hover{color:#fff;border-color:var(--turq)}
#agent .log{flex:1;overflow-y:auto;padding:14px;display:flex;flex-direction:column;gap:10px;min-height:180px}
#agent .msg{max-width:92%;padding:10px 12px;border-radius:12px;white-space:pre-wrap;word-break:break-word;line-height:1.55}
#agent .u{align-self:flex-end;background:linear-gradient(120deg,var(--indigo),#2f3a94);border-bottom-right-radius:4px}
#agent .a{align-self:flex-start;background:#0e9aa714;border:1px solid #0e9aa744;border-left:3px solid var(--turq);border-bottom-left-radius:4px}
#agent .a.err{background:#d33a5218;border-color:#d33a5266;border-left-color:var(--danger)}
#agent .srcs{display:flex;flex-wrap:wrap;gap:6px;margin-top:8px}
#agent .srcs a{font-size:11.5px;text-decoration:none;color:var(--turq);border:1px solid #0e9aa755;border-radius:var(--pill);padding:3px 10px}
#agent .srcs a:hover{background:#0e9aa722;color:#fff}
#agent .mtool{display:flex;gap:6px;margin-top:8px}
#agent .mini{background:transparent;border:1px solid var(--line);color:var(--faint);border-radius:6px;padding:3px 9px;font-size:11px;cursor:pointer;font-family:var(--font-body)}
#agent .mini:hover{color:#fff;border-color:var(--turq)}
#agent .chips{display:flex;flex-wrap:wrap;gap:6px;padding:0 14px 12px}
#agent .chips button{background:#ffffff0d;border:1px solid var(--line);color:var(--dim);border-radius:var(--pill);padding:6px 12px;font:inherit;font-size:12px;cursor:pointer;text-align:left}
#agent .chips button:hover{color:#fff;border-color:var(--amber);background:#e8a0201a}
#agent form{display:flex;gap:8px;padding:12px;border-top:1px solid var(--line);background:#10163f;align-items:flex-end}
#agent textarea{flex:1;min-height:42px;max-height:120px;resize:none;font-family:var(--font-body);font-size:14px;padding:11px 12px;line-height:1.4}
#agent .send{flex:0 0 auto;width:42px;height:42px;border-radius:var(--r-sm);border:0;background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff;cursor:pointer;font-size:16px}
#agent .send:disabled{opacity:.45;cursor:default}
#agent .hint{padding:0 14px 10px;font-size:10.5px;color:var(--faint)}
#agent .typing{display:inline-flex;gap:4px;align-items:center}
#agent .typing i{width:6px;height:6px;border-radius:50%;background:var(--turq);animation:blink 1.1s infinite}
#agent .typing i:nth-child(2){animation-delay:.18s}#agent .typing i:nth-child(3){animation-delay:.36s}
@keyframes blink{0%,60%,100%{opacity:.25}30%{opacity:1}}
@media(max-width:860px){
 header{padding:8px 12px;gap:8px}
 nav{order:3;width:100%}
 main{padding:var(--s4) 12px 96px}
 .lead{font-size:16px}
 #agent{left:10px;right:10px;width:auto}
 #agent .panel{max-height:74vh}
 .totop{left:auto;right:14px;bottom:80px}
}
@media(prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important}html{scroll-behavior:auto}}
@media print{
 header,footer,#agent,.totop,.progress,.toc,.prog-toggle,.skip,.cta{display:none!important}
 body{background:#fff;color:#000}
 main{max-width:none;padding:0}
 .card,.machine,.panelbox,.stats div,.kpi{background:#fff;border:1px solid #000;box-shadow:none}
 h1,h2,h3,.kpi b,.stats b{color:#000}
 .chart{background:#fff;border:1px solid #000}
 .tablewrap{border:1px solid #000;box-shadow:none;overflow:visible}
 table.wide{min-width:0}
 thead th,.steps-t td:first-child,.steps-t th:first-child{position:static}
}
EOF

cat > public/assets/app.js <<'EOF'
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
EOF

cat > public/assets/agent.js <<'EOF'
const KEY='chroma.chat.v2';
const SUG=[
 'Чем T858 отличается от 737 XL?',
 'Сколько соли для тёмного тона?',
 'Краситель 2 % на 200 кг — сколько кг?',
 'Почему пятна после щёлочи?',
 'Что проверяет валидатор программ?',
 'Как красить бирюзу без неравномерности?'
];
const el=(t,c,x)=>{const n=document.createElement(t);if(c)n.className=c;if(x!=null)n.textContent=x;return n;};
const load=()=>{try{const v=JSON.parse(sessionStorage.getItem(KEY));return Array.isArray(v)?v.slice(-40):[]}catch{return[]}};
const store=m=>{try{sessionStorage.setItem(KEY,JSON.stringify(m.slice(-40)))}catch{}};
let msgs=load(),busy=false;
const box=el('div');box.id='agent';
const panel=el('div','panel');panel.setAttribute('role','dialog');panel.setAttribute('aria-label','ИИ-ассистент технолога');
const head=el('div','ahead');
head.appendChild(el('span','dot'));
const title=el('div');title.appendChild(el('b',null,'Ассистент Хроматеки'));
title.appendChild(el('span','sub','технолог-колорист · база знаний цеха'));
head.appendChild(title);head.appendChild(el('span','sp'));
const bClear=el('button','iact','⌫');bClear.type='button';bClear.title='Очистить диалог';bClear.setAttribute('aria-label','Очистить диалог');
const bClose=el('button','iact','✕');bClose.type='button';bClose.title='Закрыть';bClose.setAttribute('aria-label','Закрыть ассистента');
head.appendChild(bClear);head.appendChild(bClose);
const log=el('div','log');log.setAttribute('role','log');log.setAttribute('aria-live','polite');
const chips=el('div','chips');
const form=el('form');
const ta=el('textarea');ta.rows=1;ta.placeholder='Спросите про режимы, дозы, дефекты…';ta.setAttribute('aria-label','Вопрос ассистенту');
const send=el('button','send','→');send.type='submit';send.setAttribute('aria-label','Отправить вопрос');
form.appendChild(ta);form.appendChild(send);
const hint=el('div','hint','Enter — отправить, Shift+Enter — новая строка. Ответы носят справочный характер: сверяйтесь с рецептурной картой.');
panel.appendChild(head);panel.appendChild(log);panel.appendChild(chips);panel.appendChild(form);panel.appendChild(hint);
const fab=el('button','fab','✦ Ассистент');fab.type='button';fab.setAttribute('aria-expanded','false');fab.setAttribute('aria-label','Открыть ИИ-ассистента');
box.appendChild(panel);box.appendChild(fab);document.body.appendChild(box);
function safeLink(l){
 if(!l||typeof l.href!=='string')return null;
 if(!/^\/[a-z0-9\-\/]*$/.test(l.href))return null;
 const a=el('a',null,String(l.label||l.href).slice(0,60));a.href=l.href;return a;
}
function bubble(m){
 const n=el('div','msg '+(m.role==='user'?'u':'a'+(m.error?' err':'')),m.text);
 if(m.role==='assistant'){
  if(Array.isArray(m.links)&&m.links.length){
   const s=el('div','srcs');
   m.links.slice(0,4).forEach(l=>{const a=safeLink(l);if(a)s.appendChild(a);});
   if(s.childElementCount)n.appendChild(s);
  }
  if(!m.error){
   const t=el('div','mtool');
   const c=el('button','mini','Копировать');c.type='button';
   c.addEventListener('click',async()=>{try{await navigator.clipboard.writeText(m.text);c.textContent='Скопировано';setTimeout(()=>{c.textContent='Копировать'},1600);}catch{c.textContent='Не удалось';setTimeout(()=>{c.textContent='Копировать'},1600);}});
   t.appendChild(c);n.appendChild(t);
  }else{
   const t=el('div','mtool');const r=el('button','mini','Повторить');r.type='button';
   r.addEventListener('click',()=>{const last=[...msgs].reverse().find(x=>x.role==='user');if(last)ask(last.text,true);});
   t.appendChild(r);n.appendChild(t);
  }
 }
 return n;
}
function paint(){
 log.textContent='';
 if(!msgs.length){
  log.appendChild(el('div','msg a','Здравствуйте! Я ассистент химической лаборатории «Полесье». Знаю оборудование Thies / Bellini / OBEM / STALAM, рецептуры 6 / 10 / 12 / 9, дозирование, дефекты, ISO-контроль, расчёты и работу студии. Выберите подсказку или задайте вопрос.'));
  chips.textContent='';
  SUG.forEach(s=>{const b=el('button',null,s);b.type='button';b.addEventListener('click',()=>ask(s));chips.appendChild(b);});
  chips.hidden=false;
 }else{
  chips.hidden=true;
  msgs.forEach(m=>log.appendChild(bubble(m)));
 }
 log.scrollTop=log.scrollHeight;
}
function grow(){ta.style.height='auto';ta.style.height=Math.min(120,ta.scrollHeight)+'px';}
ta.addEventListener('input',grow);
ta.addEventListener('keydown',e=>{if(e.key==='Enter'&&!e.shiftKey){e.preventDefault();form.requestSubmit();}});
function open(o){
 box.classList.toggle('open',o);fab.setAttribute('aria-expanded',String(o));
 if(o){paint();setTimeout(()=>ta.focus(),60);}else fab.focus();
}
fab.addEventListener('click',()=>open(!box.classList.contains('open')));
bClose.addEventListener('click',()=>open(false));
bClear.addEventListener('click',()=>{msgs=[];store(msgs);paint();ta.focus();});
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&box.classList.contains('open'))open(false);});
async function ask(q,retry){
 q=String(q||'').trim().slice(0,500);if(!q||busy)return;
 if(retry){while(msgs.length&&msgs[msgs.length-1].role==='assistant')msgs.pop();}
 else msgs.push({role:'user',text:q});
 store(msgs);paint();
 busy=true;send.disabled=true;ta.value='';grow();
 const wait=el('div','msg a');const t=el('span','typing');t.appendChild(el('i'));t.appendChild(el('i'));t.appendChild(el('i'));
 wait.appendChild(t);log.appendChild(wait);log.scrollTop=log.scrollHeight;
 const history=msgs.slice(-7,-1).map(m=>({role:m.role,content:String(m.text).slice(0,400)}));
 try{
  const r=await fetch('/api/agent',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({q,history})});
  const j=await r.json().catch(()=>({}));
  if(!r.ok)throw new Error(j&&j.error?j.error:'Сервер вернул ошибку '+r.status);
  msgs.push({role:'assistant',text:j.answer||'Пустой ответ',links:j.links||[]});
 }catch(err){
  msgs.push({role:'assistant',text:'Не удалось получить ответ: '+(err&&err.message?err.message:'сеть недоступна')+'. Проверьте, что сервер запущен, и повторите запрос.',error:true});
 }
 store(msgs);busy=false;send.disabled=false;paint();ta.focus();
}
form.addEventListener('submit',e=>{e.preventDefault();ask(ta.value);});
paint();
EOF

cat > api/agent.js <<'EOF'
import {json,body,rate,ip,getRecipes} from './_lib.js';
const CTRL=new RegExp('[\\u0000-\\u001F\\u007F]','g');
const cleanQ=s=>String(s??'').replace(CTRL,' ').replace(/[<>`]/g,' ').replace(/\s+/g,' ').trim().slice(0,500);
const norm=s=>cleanQ(s).toLowerCase().replace(/ё/g,'е');
const STOP=new Set(['и','в','во','на','с','со','по','для','а','но','же','бы','ли','что','как','это','у','о','об','из','за','от','до','при','не','ну','мне','нам','вы','ты','он','она','они','мы','the','a','is','of','to','сколько','какой','какая','какие','можно','нужно','подскажите','пожалуйста']);
const SUF=['иями','ями','ами','ого','его','ому','ему','ыми','ими','иях','ях','ах','ов','ев','ей','ам','ям','ой','ей','ая','яя','ое','ее','ые','ие','ый','ий','ия','ие','ья','ье','а','я','ы','и','е','о','у','ю','ь','й'];
function stem(w){if(w.length<5)return w;for(const s of SUF){if(w.length-s.length>=4&&w.endsWith(s))return w.slice(0,-s.length);}return w;}
const tok=s=>norm(s).split(/[^a-zа-я0-9%.]+/i).filter(w=>w&&!STOP.has(w)).map(stem);
const L=(href,label)=>({href,label});
const KB=[
{k:['t858','858','экоблок','эко-блок','1350'],w:6,a:'T858 — контроллер аппарата Thies «Эко-блок 1350» (SEDO, Windows CE, сенсор 640×480).\nСтруктура: шаг = 1 главная функция + до 12 параллельных. Главные: наполнение, регулятор температур, промывка, слив, дозирование, перекачка, вызов оператора, системные.\n«Старт» и «Конец» подтверждаются автоматически — наполнение к «Старту» привязывать нельзя.\nНасос и реверс — копируемые функции: задаются один раз (шаг 004) и переносятся дальше; на сливах насос останавливают явно.\nАварии: Info / Hold / Stop. Hold позволяет устранить причину и продолжить партию.',l:[L('/programs','Программы'),L('/article-kontrollery','Контроллеры'),L('/machines','Оборудование')]},
{k:['737','setex','trd','soft-trd','струйн'],w:6,a:'Setex 737 XL — контроллер струйных машин Thies TRD / Soft-TRD / TRD-DS XL для ткани: 140 °C, 3,5 бар, 3–6 канатов. Это предшественник T858: та же логика «главная + параллельные», но старее интерфейс и меньше память программ. T737 XL и T858 — контроллеры, а не самостоятельные аппараты.',l:[L('/machines','Оборудование'),L('/article-kontrollery','Контроллеры')]},
{k:['bellini','leonardo','леонардо','лорис'],w:6,a:'Loris Bellini (Италия, осн. 1949) —.complete plants для крашения и сушки пряжи. «Leonardo» — процесс-контроллер и host-ПО: рецепты, красильная кухня, интеграция дозирования, ориентация на right-first-time. На шильдике 680-Mac 1-IN11820: 680 — типоразмер, IN11820 — серийный номер.',l:[L('/machines','Оборудование')]},
{k:['obem','обем','biella','бьелла','brignana','api/ca'],w:5,a:'OBEM S.p.A., Via alla Brignana 21, 13900 Biella (Италия) — изготовитель/поставщик текстильного оборудования (запарка и фиксация пряжи, линии крашения основы). APP/ITEM API/CA/1750/1500 — инвентарный/позиционный код аппарата, используется для учёта и привязки журналов.',l:[L('/machines','Оборудование')]},
{k:['stalam','сталам','сушк','rf','вч','влажн'],w:5,a:'STALAM — сушка пряжи после крашения. RF-нагрев 27,12 МГц греет влагу внутри намотки, выравнивает влажность по слоям и быстрее конвекции. Ключевой параметр — конечная влажность: пересушка даёт лишнюю энергию и хрупкость волокна.',l:[L('/machines','Оборудование'),L('/article-energiya','Энергоэффективность')]},
{k:['активн','реактивн','ковалент','винилсульфон','mct','ремазол','левафикс'],w:5,a:'Активные красители образуют ковалентную связь с целлюлозой — отсюда высокая устойчивость к стирке.\nТри стадии: выборка (движущая сила — электролит), миграция (выравнивание до щёлочи), фиксация (щёлочь переводит целлюлозу в целлюлозат-анион).\nТипы: винилсульфон (Remazol) — 60 °C; MCT (Procion MX) — 30–40 °C; бифункциональные (Levafix CA, Novacron) — 60 °C, высокая фиксация.\nПараллельно идёт гидролиз — реакция с водой, дающая несвязанный краситель.',l:[L('/article-aktivnye-krasiteli','Химия фиксации')]},
{k:['соль','электролит','nacl','глаубер','выборк'],w:6,a:'Соль повышает выборку: снижает отрицательный заряд целлюлозы и отталкивание анионного красителя. Вводится ДО красителя.\nНормы NaCl: светлый 10–20 г/л, средний 30–50, тёмный 60–80, чёрный 80–100.\nГлауберова соль (Na2SO4·10H2O) — дозу ×2 относительно NaCl.\nДля бирюзы электролит вводят порционно: избыток резко снижает растворимость фталоцианина.',l:[L('/recipes','Рецептуры'),L('/calc','Калькулятор')]},
{k:['щелоч','щёлоч','сода','каустик','naoh','карбонат'],w:7,a:'Щёлочь запускает фиксацию. Сода кальцинированная: светлый 5–10 г/л, средний 10–15, тёмный 15–20, чёрный 20–25. Каустик (100 %): средний 1–2, тёмный 2–3, чёрный 3–4 г/л; для 50 % раствора навеску ×2.\nКРИТИЧНО: растворять только в свежей воде, не в красильной ванне — иначе гидролиз красителя в баке и осадок.\nВводить ЛИНЕЙНО 15–35 мин. Разовый сброс фиксирует краситель там, где он оказался → неисправимая неравномерность.',l:[L('/recipes','Рецептуры'),L('/article-defekty-krasheniya','Дефекты')]},
{k:['дозир','линейн','градиент','ввод'],w:7,a:'Дозирование при изотерме 60 °C — ЛИНЕЙНОЕ по времени, градиент 0. Градиент в дозировании при постоянной температуре — ошибка программирования: функция либо греет ванну, либо не завершается.\nВремя дозирования красителя: светлый 15 мин, средний 24, тёмный 35, чёрный/бирюза 40–60.\nМягчитель — линейно 5–10 мин при 40 °C.',l:[L('/programs','Программы'),L('/studio','Валидатор')]},
{k:['миграц','выравнив','равномерн'],w:6,a:'Миграция — единственное окно для выравнивания: краситель ещё не связан и перераспределяется. Выдержка после дозирования красителя и ДО щёлочи.\nНормы: светлый 10–13 мин, средний 14, тёмный 15, чёрный и бирюза 20–30 мин.\nПосле ввода щёлочи выравнивание невозможно.',l:[L('/article-aktivnye-krasiteli','Химия фиксации')]},
{k:['фиксац','выдержк','время','ph'],w:6,a:'Фиксация при 60 °C: светлый 20 мин, средний 40, тёмный 60, чёрный 60–80 мин.\npH фиксации 11–13 (при каустике 12–13), pH нейтрализации 6,5–7,0, pH водной вытяжки готовой пряжи 6,0–7,5 (ISO 3071).\nКороткая фиксация и низкий pH → несвязанный краситель и провал устойчивости.',l:[L('/recipes','Рецептуры'),L('/lab','Лаборатория')]},
{k:['мылов','отмывк','гидролизат','устойчив'],w:7,a:'Мыловка удаляет гидролизованный (несвязанный) краситель. Температура 95–98 °C, агент 1–3 г/л, 15–20 мин.\nПри 60 °C гидролизат остаётся в волокне: тон по ΔE может совпадать, а устойчивость к стирке и трению провалится.\nДля тонов >6 % и чёрного — ДВА цикла мыловки с горячей промывкой между ними.',l:[L('/article-kontrol-kachestva','Контроль качества'),L('/program9','Пр. 9')]},
{k:['слив','полный','частичн','уровень'],w:6,a:'Сливы ПОЛНЫЕ перед нейтрализацией, перед мыловкой и перед выгрузкой. Частичный слив («уровень», 0,5 мин) допустим только чтобы освободить объём под доввод химикатов.\nЧастичный слив перед нейтрализацией оставляет гидролизат и щёлочь → осадок и пятна.\nНа каждом сливе насос СТОП (защита от кавитации).',l:[L('/programs','Программы'),L('/studio','Валидатор')]},
{k:['нейтрал','уксус','кислот','кислотн'],w:6,a:'Нейтрализация уксусной кислотой 80 %: 0,5–1,5 г/л до pH 6,5–7,0. Вводится после ПОЛНОГО слива и промывки.\nДля средних и тёмных тонов применяют две нейтрализации: до мыловки (50 °C) и после (40 °C).\nНельзя лить кислоту в остаток щелочной ванны с гидролизатом — выпадет осадок.',l:[L('/recipes','Рецептуры')]},
{k:['мягчит','мягчен','катион','силикон'],w:6,a:'Мягчитель — катионный, вводится ПОСЛЕДНИМ: 40 °C, pH 5–6, 2–4 г/л, линейно 5–10 мин, выдержка 15 мин, не смывается.\nКРИТИЧНО: растворять только в свежей воде. Катионный мягчитель + анионный краситель или остатки моющего = немедленное осаждение и пятна.\nПеред мягчителем обязателен полный слив и нейтрализация.',l:[L('/program9','Пр. 9')]},
{k:['бирюз','фталоциан','turquoise','blue21','агрегац'],w:7,a:'Бирюзовые активные красители — фталоцианиновые (например, Reactive Blue 21): крупная молекула, низкая диффузия, склонность к агрегации.\nПравила: растворять в свежей воде 60 °C с секвестрантом; электролит порционно; дозирование 30–40 мин; миграция 20–30 мин; каустик дозировать осторожно (избыток уводит оттенок в зелень).\nОтмывка двойная — иначе низкая устойчивость к мокрому трению.',l:[L('/program9','Пр. 9 и бирюза')]},
{k:['черн','чёрн','глубок','темн','тёмн','>6'],w:6,a:'Глубокие тона (>6 %): соль 80–100 г/л, сода 20–25 + каустик 3–4 г/л, дозирование красителя 40–60 мин, миграция 20–30 мин, фиксация 60–80 мин.\nОтмывка: холодная промывка → нейтрализация → мыловка 98 °C 20 мин → горячая промывка 90 °C → вторая мыловка → нейтрализация → мягчитель.\nОдин цикл мыловки для >6 % недостаточен.',l:[L('/program9','Пр. 9'),L('/recipes','Рецептуры')]},
{k:['пятн','осадок','бронз','агрегат'],w:6,a:'Пятна и осадок: щёлочь или мягчитель растворены в ванне с красителем; жёсткая вода; неполный слив перед нейтрализацией; нерастворённая соль.\nУстранение: свежая вода под щёлочь и мягчитель, секвестрант 1–2 г/л, полные сливы, полное растворение соли перед перекачкой.',l:[L('/article-defekty-krasheniya','Дефекты')]},
{k:['неравномер','полос','кольц','разнотон','перекрас'],w:6,a:'Неравномерность: быстрый ввод щёлочи, слабый расход, неравномерная намотка (плотность 0,35–0,45 г/см³), короткая миграция.\nПолосы/каналаобразование: низкая циркуляция, деформация бобин, воздух в системе.\nРазнотон между партиями: отклонения доз, времени, температуры, pH и качества воды → стандартизация, lab-dip, контроль ΔE.',l:[L('/article-defekty-krasheniya','Дефекты'),L('/studio','Брак и перекрасы')]},
{k:['пена','пеногас','вспенив'],w:4,a:'Пена: избыток смачивателя, высокая скорость насоса, подсос воздуха. Пеногаситель 0,2–0,5 г/л (низкопенный смачиватель для струйных аппаратов), снизить обороты, устранить подсос. Силиконовые пеногасители на пряже применять осторожно — риск пятен.',l:[L('/lab','Химикаты')]},
{k:['жестк','желез','вод','секвестр','кальц'],w:6,a:'Технологическая вода: жёсткость <1–2 °dH, железо <0,1 мг/л, марганец <0,05 мг/л, pH 6,5–7,5, взвеси <5 мг/л.\nЖёсткая вода даёт кальциевые осадки, потерю яркости и агрегацию фталоцианинов → секвестрант 0,5–2 г/л обязателен.\nВода — такой же химикат, как соль и щёлочь: ведите паспорт воды.',l:[L('/article-voda-i-stoki','Вода и стоки')]},
{k:['сток','очистк','эколог','хпк','бпк','цветност'],w:5,a:'Стоки активного крашения: pH 10–12, высокая цветность и солесодержание, высокое ХПК при низком БПК (плохо биоразлагаемы).\nСхема: усреднение и нейтрализация → коагуляция/флокуляция → биология → мембраны (NF/RO) для возврата воды.\nРаздельный сбор концентрированных ванн дешевле, чем очистка всего потока.',l:[L('/article-voda-i-stoki','Вода и стоки')]},
{k:['энерг','пар','эконом','рекупер','конденсат','насос'],w:5,a:'Резервы энергии: снижение модуля ванны; рекуперация тепла горячих сливов 60–98 °C; частотный привод насоса (мощность ∝ куб оборотов: 75 % оборотов ≈ 42 % мощности); возврат конденсата; изоляция и пароотводчики; right-first-time (отсутствие перекрасов).\nИзмеряйте пар и воду на кг пряжи и долю перекрасов.',l:[L('/article-energiya','Энергоэффективность'),L('/studio','KPI RFT')]},
{k:['iso','устойчив','стирк','трени','пот','свет','серая','шкал'],w:6,a:'Контроль устойчивости: ISO 105-C06 (стирка), X12 (трение), E04 (пот), B02 (свет); серые шкалы A02 (изменение цвета) и A03 (закрашивание).\nОриентиры: стирка ≥4 балла, сухое трение ≥4, мокрое ≥3 (тёмные ≥2–3).\npH водной вытяжки — ISO 3071.',l:[L('/article-kontrol-kachestva','Контроль качества'),L('/lab','Лаборатория')]},
{k:['delta','δe','lab','лаб','спектр','метамер','d65','cie'],w:6,a:'Инструментальный контроль: CIE L*a*b*, источник D65, наблюдатель 10°, допуск ΔE2000 ≤ 0,8–1,0 для коммерческой партии (ΔE2000 ближе к визуальной оценке, чем ΔE*ab).\nМетамерия: совпадение при одном источнике и расхождение при другом — проверяйте D65 / TL84 / A.\nlab-dip — лабораторная вытяжка для утверждения тона до производства.',l:[L('/article-kontrol-kachestva','Контроль качества')]},
{k:['расчет','расчёт','навеск','owf','модул','lr','формул','кг','г/л'],w:6,a:'Формулы:\n• Краситель, кг = (% owf / 100) × загрузка, кг\n• Химикат, кг = (доза, г/л × объём ванны, л) / 1000\n• Модуль ванны LR = объём, л / загрузка, кг\nПример: 200 кг, 1600 л → LR 1:8; 2 % owf → 4 кг красителя; соль 40 г/л → 64 кг.\nНапишите цифры в вопросе — посчитаю сам.',l:[L('/calc','Калькулятор'),L('/article-raschet-doz','Расчёт доз')]},
{k:['програм','пр6','пр10','пр12','пр9','пр14','шаг','лист'],w:6,a:'Действующие программы на «Эко-блок 1350» (5 рядов, 1600 л):\n• пр. 6 — светлый ≤1 %, 38 шагов, сода, фиксация 20 мин\n• пр. 10 — средний 1–3 %, 46 шагов, сода + каустик, фиксация 40 мин\n• пр. 12 — тёмный 3–6 %, 46 шагов, фиксация 60 мин\n• пр. 9 — >6 % и бирюза, 52 шага, фиксация 70 мин, две мыловки, мягчитель\nВсе листы — на странице программ.',l:[L('/programs','Пошаговые программы'),L('/program9','Аудит пр. 9')]},
{k:['валидатор','ошибк','проверк','правил','автоисправ'],w:6,a:'Валидатор программ в Студии технолога проверяет 25 правил: старт/конец, нумерация, линейное дозирование, свежая вода под щёлочь и мягчитель, порядок соль→краситель→щёлочь, миграция и фиксация по тону, полные сливы, заданные выдержки, насос СТОП, мыловка 95–98 °C, дубли блоков, двойная мыловка для >6 %, единицы объёма.\nЕсть автоисправление и журнал проверок.',l:[L('/studio','Студия технолога')]},
{k:['студи','партия','журнал','склад','kpi','rft','брак','канбан'],w:5,a:'Студия технолога: журнал партий (поиск, фильтры, перетаскивание, массовые действия, CSV), брак и перекрасы (канбан + Парето), склад химикатов (остатки, сроки, движения, расход по программе), KPI right-first-time (гейдж, тренд, ΔE, разрезы), программы и валидатор, калькулятор градиентов, рецептуры.\nОтмена действия — Ctrl+Z.',l:[L('/studio','Студия технолога')]},
{k:['безопас','охран','сиз','ожог','каустик','перчатк'],w:5,a:'Охрана труда: каустик и концентрированная уксусная кислота — щиток, перчатки, фартук, вентиляция. Щёлочь в глаза — промывать водой 15 минут и обратиться за медпомощью. Не смешивать кислоту и щёлочь вне аппарата (бурная экзотермия). Аппарат не открывать до сброса давления и охлаждения ниже 80 °C.',l:[L('/lab','Лаборатория')]},
{k:['реверс','циркуляц','насос','перепад','намотк'],w:5,a:'Циркуляция двусторонняя: I→4 мин / I←6 мин, насос 75 %. Реверс выравнивает тон по слоям бобины. Перепад давления не должен «плавать»; избыточный расход деформирует намотку. Плотность намотки 0,35–0,45 г/см³. На сливах насос останавливают.',l:[L('/programs','Программы')]},
{k:['авари','hold','stop','info','alarm','ошибк'],w:5,a:'T858 различает три уровня аварий: Info (информация), Hold (удержание — можно устранить причину и продолжить), Stop (останов с перезапуском шага). Ручной режим (Manual) — для проверки исполнительных механизмов. Перед новой программой прогоняют «водный» тест без химикатов.',l:[L('/article-kontrollery','Контроллеры')]}
];
const PROG={'6':'Программа 6 · светлый ≤1 % · 38 шагов · сода 5–10 г/л · фиксация 20 мин · мыловка 98 °C 15 мин','10':'Программа 10 · средний 1–3 % · 46 шагов · сода 10–15 + каустик 1–2 г/л · фиксация 40 мин · две нейтрализации','12':'Программа 12 · тёмный 3–6 % · 46 шагов · сода 15–20 + каустик 2–3 г/л · фиксация 60 мин · мыловка 20 мин','9':'Программа 9 · >6 % и бирюза · 52 шага · дозирование 40 мин · миграция 20 мин · фиксация 70 мин · две мыловки 98 °C по 20 мин · мягчитель в свежей воде','14':'Программа 14 · чёрный (проект) · ~54 шага · соль 80–100 г/л · фиксация 60–80 мин · мыловка ×2'};
const nums=s=>{const m=norm(s).match(/\d+(?:[.,]\d+)?/g);return m?m.map(x=>parseFloat(x.replace(',','.'))):[];};
function tryCalc(q){
 const t=norm(q),n=nums(t);
 const hasOwf=/%|owf|оuf/.test(t),hasGl=/г\s*\/\s*л|г\/л|гл/.test(t),hasL=/\bл\b|литр|ванн|объем|обьем/.test(t),hasKg=/кг|загрузк/.test(t);
 if(/модул|lr|соотнош/.test(t)&&n.length>=2){const a=n[0],b=n[1],vol=Math.max(a,b),load=Math.min(a,b);
  return{answer:'Модуль ванны LR = объём / загрузка = '+vol+' л / '+load+' кг = 1 : '+(vol/load).toFixed(1)+'.\nЧем ниже модуль, тем меньше воды нагревается и сливается — прямая экономия пара и химикатов.',links:[L('/calc','Калькулятор'),L('/article-raschet-doz','Расчёт доз')]};}
 if(hasOwf&&hasKg&&n.length>=2){const pct=n.find(x=>x<=15)||n[0],load=n.find(x=>x>=20)||n[1];
  return{answer:'Краситель: '+pct+' % owf × '+load+' кг / 100 = '+(pct/100*load).toFixed(3)+' кг.\nПроверьте тон: ≤1 % светлый, 1–3 % средний, 3–6 % тёмный, >6 % глубокий (пр. 9).',links:[L('/calc','Калькулятор'),L('/recipes','Рецептуры')]};}
 if(hasGl&&hasL&&n.length>=2){const dose=n[0],vol=n.find(x=>x>=100)||n[1];
  return{answer:'Навеска: '+dose+' г/л × '+vol+' л / 1000 = '+(dose*vol/1000).toFixed(2)+' кг.\nЕсли это каустик 50 % — навеску удвойте: '+(dose*vol/1000*2).toFixed(2)+' кг раствора.',links:[L('/calc','Калькулятор')]};}
 return null;
}
function progLookup(q){
 const m=norm(q).match(/(?:пр\.?|программ\w*)\s*№?\s*(6|9|10|12|14)\b/);
 if(!m)return null;
 return{answer:PROG[m[1]]+'\nПолный пошаговый лист и температурный профиль — на странице программ.',links:[L('/programs','Пошаговые программы'),L('/program9','Аудит пр. 9')]};
}
function retrieve(q,history){
 let qt=tok(q);
 if(qt.length<3&&Array.isArray(history)){
  const prev=[...history].reverse().find(h=>h&&h.role==='user');
  if(prev)qt=qt.concat(tok(prev.content).slice(0,6));
 }
 const set=new Set(qt),nq=norm(q);
 const scored=KB.map(e=>{
  let s=0;
  e.k.forEach(k=>{const kk=stem(k);if(set.has(kk))s+=e.w;if(k.length>4&&nq.includes(k))s+=Math.round(e.w*0.7);});
  return{e,s};}).filter(x=>x.s>0).sort((a,b)=>b.s-a.s);
 return scored;
}
export default async function(req,res){
 if(req.method!=='POST')return json(res,{error:'method'},405);
 if(!rate(ip(req),'agent',30,60000))return json(res,{error:'Слишком много запросов, подождите минуту'},429);
 const b=await body(req);
 const q=cleanQ(b.q);
 if(!q)return json(res,{answer:'Задайте вопрос — например: «сколько соли для тёмного тона?» или «краситель 2 % на 200 кг».',links:[L('/programs','Программы')]});
 const history=Array.isArray(b.history)?b.history.slice(-6).map(h=>({role:h&&h.role==='user'?'user':'assistant',content:cleanQ(h&&h.content).slice(0,400)})):[];
 const calc=tryCalc(q),prog=progLookup(q),hits=retrieve(q,history);
 const top=hits.slice(0,3).filter((x,i)=>i===0||x.s>=hits[0].s*0.55);
 if(process.env.AI_API_KEY&&process.env.AI_API_URL){
  try{
   const brief=top.map(x=>x.e.a).join('\n---\n').slice(0,3500);
   const sys='Ты — ведущий технолог-колорист химической лаборатории ОАО «Полесье» (Пинск, Беларусь). Отвечай по-русски, кратко и по делу, с конкретными цифрами (°C, мин, г/л, % owf, pH). Опирайся на приведённую базу знаний цеха; если данных не хватает — скажи об этом прямо и предложи проверить рецептурную карту. Оборудование: Thies Эко-блок 1350 (T858), Thies TRD (Setex 737 XL), Loris Bellini Leonardo (поставщик OBEM SpA, Biella), сушилка STALAM. Программы: 6 светлый, 10 средний, 12 тёмный, 9 глубокий >6 % и бирюза.\n\nБАЗА ЗНАНИЙ:\n'+brief;
   const messages=[{role:'system',content:sys}].concat(history.map(h=>({role:h.role,content:h.content}))).concat([{role:'user',content:q}]);
   const r=await fetch(process.env.AI_API_URL,{method:'POST',signal:AbortSignal.timeout(12000),
    headers:{'Content-Type':'application/json',Authorization:'Bearer '+process.env.AI_API_KEY},
    body:JSON.stringify({model:process.env.AI_MODEL||'gpt-4o-mini',temperature:0.2,max_tokens:700,messages})});
   if(r.ok){const j=await r.json();const a=j.choices&&j.choices[0]&&j.choices[0].message&&j.choices[0].message.content;
    if(a){const links=[];const seen=new Set();top.forEach(x=>(x.e.l||[]).forEach(l=>{if(!seen.has(l.href)){seen.add(l.href);links.push(l);}}));
     return json(res,{answer:String(a).slice(0,4000),links:links.slice(0,4),source:'llm'});}}
  }catch{}
 }
 if(calc)return json(res,{answer:calc.answer,links:calc.links,source:'calc'});
 if(prog&&(!top.length||hits[0].s<8))return json(res,{answer:prog.answer,links:prog.links,source:'kb'});
 if(top.length){
  const answer=top.map(x=>x.e.a).join('\n\n');
  const links=[];const seen=new Set();
  top.forEach(x=>(x.e.l||[]).forEach(l=>{if(!seen.has(l.href)){seen.add(l.href);links.push(l);}}));
  if(prog)links.unshift(L('/programs','Пошаговые программы'));
  return json(res,{answer,links:links.slice(0,4),source:'kb',confidence:Math.min(1,hits[0].s/12)});
 }
 try{
  const rec=(await getRecipes()).filter(r=>norm(q).includes(norm(r.tone)));
  if(rec.length)return json(res,{answer:'Из реестра рецептур: '+rec.map(r=>r.name+' ('+r.tone+', фиксация '+r.fix+')').join('; '),links:[L('/recipes','Рецептуры'),L('/studio','Студия')],source:'kb'});
 }catch{}
 return json(res,{answer:'Не нашёл точного ответа в базе знаний. Я уверенно отвечаю про:\n• оборудование — T858, Setex 737 XL, Bellini Leonardo, OBEM, STALAM;\n• химию — соль, сода, каустик, уксус, мягчитель, секвестрант;\n• режимы — дозирование, миграция, фиксация, мыловка, сливы, pH;\n• дефекты — пятна, неравномерность, полосы, разнотон, устойчивость;\n• качество — ISO 105, ΔE2000, метамерия, lab-dip;\n• расчёты — навески, % owf, г/л, модуль ванны (напишите цифры);\n• программы 6 / 10 / 12 / 9 и валидатор.\nПереформулируйте вопрос или откройте разделы ниже.',links:[L('/programs','Программы'),L('/articles','Статьи'),L('/glossary','Словарь'),L('/calc','Калькулятор')],source:'kb',confidence:0});
}
EOF

node tools/check.mjs
node build.mjs
node tools/build-programs.mjs
node tools/build9.mjs
node tools/postbuild.mjs
node tools/verify.mjs

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
sleep 2

node - <<'NODEEOF'
const base='http://localhost:8080';
let bad=0;
const css=await(await fetch(base+'/assets/app.css')).text();
for(const t of ['--font-display','.hintbox','.chart','.tone','.steps-t','#agent .panel','.totop','.legend']){
 const ok=css.includes(t);if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+'CSS '+t);
}
for(const p of ['/','/programs','/program9','/machines','/recipes','/lab','/calc','/articles','/glossary']){
 const r=await fetch(base+p);const t=await r.text();
 const ok=r.status===200&&!/ style="/.test(t);
 if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+p+' '+r.status);
}
const qs=['Чем T858 отличается от 737 XL?','сколько соли для тёмного тона','краситель 2 % на 200 кг сколько кг','почему пятна после щёлочи','как красить бирюзу','что проверяет валидатор','программа 9','модуль ванны 1600 л 200 кг'];
for(const q of qs){
 const r=await fetch(base+'/api/agent',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({q,history:[]})});
 const j=await r.json();
 const ok=r.status===200&&j.answer&&j.answer.length>60;
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'бот «'+q.slice(0,32)+'» → '+(j.source||'?')+', '+(j.answer||'').length+' симв., ссылок '+((j.links||[]).length));
}
const ctx=await(await fetch(base+'/api/agent',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({q:'а для тёмного?',history:[{role:'user',content:'сколько соли для светлого тона'},{role:'assistant',content:'Соль 10-20 г/л'}]})})).json();
console.log((ctx.answer&&ctx.answer.includes('60')?'OK   ':'FAIL ')+'бот держит контекст диалога');
console.log(bad?'\nОШИБОК: '+bad:'\nДИЗАЙН И АССИСТЕНТ ГОТОВЫ');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ОБНОВЛЕНО: дизайн-система + профессиональный ассистент ==="
echo "Запуск: node dev-server.mjs"
echo "Сайт:   http://localhost:8080"
