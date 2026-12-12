set -e
cd ~/chromateka-polesia

cat > tools/build-home.mjs <<'EOF'
import fs from 'node:fs/promises';
import {SITE,NAV,RULES,ARTICLES,GLOSSARY,DEFECTS,MACHINES} from '../src/content.mjs';
import {RULES as VRULES} from '../public/assets/validate.js';
const esc=s=>String(s??'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
const I={
 spool:'<path d="M8 20h8l-1.4-13h-5.2z"/><path d="M9.2 10h5.6M8.9 13h6.2M8.6 16h6.8"/><path d="M12 7c0-3 3-4 5-3"/>',
 drop:'<path d="M12 3.5c3.4 4 5.5 6.6 5.5 9.3A5.5 5.5 0 0 1 12 18.3a5.5 5.5 0 0 1-5.5-5.5C6.5 10.1 8.6 7.5 12 3.5z"/><path d="M9.4 13.2a2.7 2.7 0 0 0 2.6 2.4"/>',
 steps:'<path d="M4 6h4v4H4zM4 14h4v4H4z"/><path d="M11 7h9M11 10h6M11 15h9M11 18h6"/>',
 flask:'<path d="M10 3h4M11 3v6.2L6.4 17a2 2 0 0 0 1.7 3h7.8a2 2 0 0 0 1.7-3L13 9.2V3"/><path d="M8.2 14h7.6"/>',
 book:'<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H19v15H6.5A2.5 2.5 0 0 0 4 20.5z"/><path d="M8 7h7M8 10.5h7"/>',
 calc:'<rect x="4.5" y="3" width="15" height="18" rx="2"/><path d="M8 7h8M8 12h2M14 12h2M8 16h2M14 16h2"/>',
 terms:'<path d="M5 4h14v16l-7-3.6L5 20z"/><path d="M9 8h6M9 11.5h4"/>',
 studio:'<path d="M4 7h10M18 7h2M4 12h4M12 12h8M4 17h9M17 17h3"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="15" cy="17" r="2"/>'
};
const svg=k=>'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+I[k]+'</svg>';
const steps=38+46+46+52;
const METRICS=[
 ['Аппараты',MACHINES.length,'Thies · Bellini · STALAM','m1'],
 ['Программы',4,'пр. 6 · 10 · 12 · 9','m2'],
 ['Шагов',steps,'суммарно в листах','m3'],
 ['Статей',ARTICLES.length,'база знаний технолога','m4'],
 ['Правил',VRULES.length,'валидатор программ','m5']
];
const TILES=[
 ['/machines','Оборудование','Паспорт парка: Thies eco-bloc 1350 (T858), TRD (Setex 737 XL), Bellini Leonardo / OBEM, сушилка STALAM.','4 аппарата','spool','t1'],
 ['/recipes','Рецептуры','Дозы по тонам, фиксация, мыловка и обязательные правила ввода химикатов.','4 тона','drop','t2'],
 ['/programs','Программы','Полные пошаговые листы пр. 6, 10, 12 и 9 с поиском по шагам и профилями.','182 шага','steps','t3'],
 ['/lab','Лаборатория','Методики, ISO-контроль устойчивости, справочник химикатов, охрана труда.','ISO · pH · ΔE','flask','t4'],
 ['/articles','Статьи','Химия фиксации, дефекты и их устранение, расчёты, качество, вода, энергия.','7 материалов','book','t5'],
 ['/calc','Калькулятор','Навески красителя и химикатов, модуль ванны, пересчёт при смене загрузки.','г/л → кг','calc','t6'],
 ['/glossary','Словарь','Термины крашения и колористики: owf, выборка, фиксация, ΔE, метамерия.','18 терминов','terms','t7'],
 ['/studio','Студия технолога','Журнал партий, брак, склад, KPI right-first-time, редактор и валидатор программ.','рабочее место','studio','t8']
];
const body='<div class="hero"><span class="kicker">'+esc(SITE.org)+' · Пинск · Брестская область</span>'
 +'<h1>Хроматека Полесья — цвет под контролем</h1>'
 +'<p class="lead">Единая цифровая среда химической лаборатории: рецептуры и пошаговые программы крашения, паспорт оборудования, методики контроля, расчёт доз и ИИ-ассистент технолога.</p>'
 +'<p class="cta"><a class="btn" href="/programs">Программы крашения</a><a class="btn ghost" href="/studio">Студия технолога</a><a class="btn ghost" href="/calc">Калькулятор доз</a></p></div>'
 +'<section class="metrics" aria-label="Показатели базы">'+METRICS.map(m=>'<div class="metric '+m[3]+'"><span class="metric-k">'+esc(m[0])+'</span><b>'+m[1]+'</b><span class="metric-s">'+esc(m[2])+'</span></div>').join('')+'</section>'
 +'<h2>Разделы</h2>'
 +'<nav class="tiles" aria-label="Разделы лаборатории">'+TILES.map((t,i)=>'<a class="tile '+t[5]+'" href="'+t[0]+'">'
  +'<span class="tile-top"><span class="tile-ic">'+svg(t[4])+'</span><span class="tile-ix">'+String(i+1).padStart(2,'0')+'</span></span>'
  +'<span class="tile-title">'+esc(t[1])+'</span>'
  +'<span class="tile-desc">'+esc(t[2])+'</span>'
  +'<span class="tile-foot"><span class="tile-meta">'+esc(t[3])+'</span><span class="tile-go">Открыть<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h13M13 6l6 6-6 6"/></svg></span></span>'
  +'</a>').join('')+'</nav>'
 +'<h2>Правила цеха</h2><ol class="protocol">'+RULES.map(r=>'<li>'+esc(r)+'</li>').join('')+'</ol>'
 +'<p class="note">Дозы красителя, соли, соды и каустика задаются рецептурной картой тона. Программы проверяются валидатором из '+VRULES.length+' правил; в студии доступно автоматическое и пошаговое ручное исправление.</p>'
 +'<p class="cta"><a class="btn" href="/studio">Открыть валидатор</a> <a class="btn ghost" href="/program9">Аудит программы 9</a></p>';
const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h==='/'?' aria-current="page"':'')+'>'+esc(t)+'</a>').join('');
const html='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="dark"><meta name="theme-color" content="#141a4d">'
 +'<title>Хроматека Полесья — цифровая химическая лаборатория ОАО «Полесье», Пинск</title>'
 +'<meta name="description" content="Рецептуры и пошаговые программы крашения хлопка, паспорт оборудования Thies / Bellini / OBEM / STALAM, методики ISO-контроля, калькулятор доз, студия технолога и ИИ-ассистент.">'
 +'<link rel="canonical" href="'+SITE.url+'/"><link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg"><link rel="manifest" href="/manifest.webmanifest">'
 +'<meta property="og:title" content="Хроматека Полесья"><meta property="og:description" content="Цифровая лаборатория крашения ОАО «Полесье», Пинск"><meta property="og:type" content="website"><meta property="og:url" content="'+SITE.url+'/">'
 +'<link rel="stylesheet" href="/assets/app.css">'
 +'<script type="application/ld+json">'+JSON.stringify({"@context":"https://schema.org","@type":"Organization",name:SITE.org,email:SITE.email,address:{"@type":"PostalAddress",addressLocality:"Пинск",addressRegion:"Брестская область",addressCountry:"BY"}})+'</script>'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand"><b>ХРОМАТЕКА</b></span><nav>'+nav+'</nav></header><main id="main">'+body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+' · <a href="mailto:'+SITE.email+'">'+SITE.email+'</a></p><p>Хроматека Полесья · цифровая химическая лаборатория · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script><script src="/assets/agent.js"></script></body></html>';
await fs.writeFile('public/index.html',html,'utf8');
console.log('index.html: '+TILES.length+' плиток, '+METRICS.length+' метрик, '+RULES.length+' правил');
EOF

cat >> public/assets/app.css <<'EOF'
/* Плитки разделов и метрики — профессиональная карточная система */
.metrics{display:grid;gap:12px;grid-template-columns:repeat(auto-fit,minmax(158px,1fr));margin:var(--s5) 0 var(--s6)}
.metric{position:relative;overflow:hidden;display:flex;flex-direction:column;justify-content:flex-start;gap:2px;
 min-height:112px;padding:16px 14px 14px;border:1px solid var(--line);border-radius:var(--r);
 background:linear-gradient(160deg,var(--surface),var(--surface2));box-shadow:var(--e1)}
.metric::before{content:"";position:absolute;left:0;right:0;top:0;height:3px;background:var(--mc,var(--turq))}
.metric.m1{--mc:#0e9aa7}.metric.m2{--mc:#e8a020}.metric.m3{--mc:#c22f4c}.metric.m4{--mc:#7fb069}.metric.m5{--mc:#1f6fb2}
.metric-k{font-family:var(--font-mono);font-size:10.5px;letter-spacing:.16em;text-transform:uppercase;color:var(--faint);font-weight:700}
.metric b{font-family:var(--font-display);font-size:34px;line-height:1.05;color:#fff;font-variant-numeric:tabular-nums lining-nums;margin:2px 0 0}
.metric-s{font-size:12px;color:var(--dim);line-height:1.35;margin-top:auto}
.tiles{display:grid;gap:14px;grid-template-columns:repeat(auto-fit,minmax(272px,1fr));margin:var(--s3) 0 var(--s5)}
.tile{position:relative;overflow:hidden;display:flex;flex-direction:column;gap:9px;min-height:206px;
 padding:18px;border:1px solid var(--line);border-radius:var(--r-lg);text-decoration:none;color:var(--txt);
 background:linear-gradient(158deg,var(--surface) 0%,var(--surface2) 100%);box-shadow:var(--e1);
 transition:transform var(--t) var(--ease),border-color var(--t),box-shadow var(--t)}
.tile::before{content:"";position:absolute;left:0;top:0;bottom:0;width:3px;background:var(--tc,var(--turq));opacity:.75;transition:opacity var(--t)}
.tile.t1{--tc:#0e9aa7}.tile.t2{--tc:#e8a020}.tile.t3{--tc:#c22f4c}.tile.t4{--tc:#7fb069}
.tile.t5{--tc:#1f6fb2}.tile.t6{--tc:#b0348c}.tile.t7{--tc:#5a6b9e}.tile.t8{--tc:#d33a52}
.tile:hover,.tile:focus-visible{transform:translateY(-3px);border-color:var(--tc,var(--turq));box-shadow:var(--e2)}
.tile:hover::before,.tile:focus-visible::before{opacity:1}
.tile-top{display:flex;align-items:center;justify-content:space-between;gap:10px}
.tile-ic{display:inline-flex;align-items:center;justify-content:center;width:38px;height:38px;border-radius:11px;
 color:var(--tc,var(--turq));background:#ffffff0d;border:1px solid var(--line-soft)}
.tile-ic svg{width:21px;height:21px}
.tile-ix{font-family:var(--font-mono);font-size:11px;letter-spacing:.12em;color:var(--faint);font-weight:700}
.tile-title{font-family:var(--font-display);font-size:19px;font-weight:700;letter-spacing:.01em;color:#fff;line-height:1.2}
.tile-desc{font-size:13.5px;line-height:1.55;color:var(--dim);flex:1}
.tile-foot{display:flex;align-items:center;justify-content:space-between;gap:10px;margin-top:auto;padding-top:11px;border-top:1px solid var(--line-soft)}
.tile-meta{font-family:var(--font-mono);font-size:10.5px;letter-spacing:.1em;text-transform:uppercase;color:var(--faint)}
.tile-go{display:inline-flex;align-items:center;gap:6px;font-family:var(--font-display);font-size:13.5px;font-weight:700;letter-spacing:.05em;color:var(--tc,var(--turq))}
.tile-go svg{width:15px;height:15px;transition:transform var(--t) var(--ease)}
.tile:hover .tile-go svg,.tile:focus-visible .tile-go svg{transform:translateX(4px)}
.protocol{list-style:none;counter-reset:pr;padding:0;margin:var(--s3) 0 var(--s5);display:grid;gap:8px}
.protocol li{counter-increment:pr;position:relative;padding:13px 16px 13px 56px;border:1px solid var(--line-soft);
 border-radius:var(--r);background:#ffffff08;font-size:14.5px;line-height:1.55}
.protocol li::before{content:counter(pr,decimal-leading-zero);position:absolute;left:16px;top:13px;
 font-family:var(--font-mono);font-size:12px;font-weight:700;color:var(--turq);letter-spacing:.06em}
.card{display:flex;flex-direction:column;gap:8px;min-height:158px}
.card p{flex:1}
.card .cta{margin-top:auto;padding-top:10px;border-top:1px solid var(--line-soft)}
main{padding-bottom:132px}
@media(max-width:860px){
 .metrics{grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px}
 .metric{min-height:104px;padding:14px 12px 12px}
 .metric b{font-size:30px}
 .tiles{grid-template-columns:1fr;gap:12px}
 .tile{min-height:0;padding:16px}
 main{padding-bottom:150px}
 #agent .fab{width:52px;height:52px;padding:0;border-radius:50%;font-size:20px}
 #agent .fab .fab-t{display:none}
}
@media print{.tiles,.metrics{display:block}.tile,.metric{break-inside:avoid;margin-bottom:8px}}
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/agent.js';
let s=fs.readFileSync(f,'utf8');
if(!s.includes('fab-t')){
 s=s.replace("const fab=el('button','fab','✦ Ассистент');",
  "const fab=el('button','fab');fab.appendChild(el('span','fab-i','✦'));fab.appendChild(el('span','fab-t','Ассистент'));");
 fs.writeFileSync(f,s);console.log('OK   agent.js: компактная кнопка на мобильном');
} else console.log('• agent.js: кнопка уже компактная');
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
if(!j.scripts.build.includes('build-home')){
 j.scripts.build='node build.mjs && node tools/build-home.mjs && node tools/build-programs.mjs && node tools/build9.mjs && node tools/postbuild.mjs';
 fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');console.log('OK   build: добавлена генерация главной');
}
NODEEOF

cat >> public/assets/app.css <<'EOF'
#agent .fab .fab-i{font-size:20px;line-height:1}
#agent .fab .fab-t{line-height:1}
EOF

node tools/check.mjs
node build.mjs
node tools/build-home.mjs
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
const base='http://localhost:8080';let bad=0;
const h=await(await fetch(base+'/')).text();
const need=['class="tiles"','class="tile t1"','class="metrics"','class="metric m1"','class="protocol"','tile-title','tile-desc','tile-meta','tile-go','<svg viewBox="0 0 24 24"'];
for(const k of need){const ok=h.includes(k);if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+k);}
const tiles=(h.match(/class="tile t/g)||[]).length;
const metrics=(h.match(/class="metric m/g)||[]).length;
const rules=(h.match(/<li>/g)||[]).length;
console.log((tiles===8?'OK   ':'FAIL ')+'плиток: '+tiles);
console.log((metrics===5?'OK   ':'FAIL ')+'метрик: '+metrics);
console.log((rules>=7?'OK   ':'FAIL ')+'правил в протоколе: '+rules);
const ok182=h.includes('>182<');if(!ok182)bad++;console.log((ok182?'OK   ':'FAIL ')+'актуальное число шагов 182');
const css=await(await fetch(base+'/assets/app.css')).text();
for(const k of ['.tile:hover','.metric::before','.protocol li::before','.tile-go svg']){
 const ok=css.includes(k);if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+'CSS '+k);}
for(const p of ['/','/articles','/programs','/machines','/studio']){
 const r=await fetch(base+p);const t=await r.text();
 const ok=r.status===200&&!/ style="/.test(t);if(!ok)bad++;console.log((ok?'OK   ':'FAIL ')+p+' '+r.status);}
console.log(bad?'\nОШИБОК: '+bad:'\nКАРТОЧКИ ОБНОВЛЕНЫ: плитки, метрики, протокол правил');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ГОТОВО: новая карточная система главной страницы ==="
echo "Запуск: node dev-server.mjs → http://localhost:8080"
