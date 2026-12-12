set -e
cd ~/chromateka-polesia

node - <<'NODEEOF'
import fs from 'node:fs';

const hf='tools/build-home.mjs';
let h=fs.readFileSync(hf,'utf8');
const a1='<nav class="tiles" aria-label="Разделы лаборатории">';
const a2='</a>\').join(\'\')+\'</nav>\'';
if(h.includes(a1)){h=h.replace(a1,'<section class="tiles" aria-label="Разделы лаборатории">');}
h=h.replace("+'</nav>'","+'</section>'");
fs.writeFileSync(hf,h);
console.log('OK   build-home: плитки выведены из <nav> в <section>');

const cf='public/assets/app.css';
const lines=fs.readFileSync(cf,'utf8').split('\n');
let n=0;
const out=lines.map(l=>{
 if(/^(\s*)nav(?=[\s:{\[.])/.test(l)){n++;return l.replace(/^(\s*)nav/,'$1header nav');}
 return l;
});
fs.writeFileSync(cf,out.join('\n'));
console.log('OK   app.css: правила навигации ограничены header nav ('+n+' строк)');
NODEEOF

cat >> public/assets/app.css <<'EOF'
/* Адаптация плиток: текст переносится, наследование шапки исключено */
html{scroll-padding-top:104px}
.tiles{overflow:visible;-webkit-mask-image:none;mask-image:none;align-items:stretch}
.toc{overflow:visible;-webkit-mask-image:none;mask-image:none}
.tile{min-width:0;white-space:normal;font-family:var(--font-body);letter-spacing:0}
.tile-top{min-width:0}
.tile-title{white-space:normal;overflow-wrap:anywhere;word-break:normal;hyphens:auto}
.tile-desc{display:block;min-width:0;white-space:normal;overflow-wrap:anywhere;word-break:normal;hyphens:auto;
 font-family:var(--font-body);font-size:13.5px;line-height:1.58;letter-spacing:0;color:var(--dim)}
.tile-foot{flex-wrap:wrap;row-gap:6px;min-width:0}
.tile-meta{white-space:normal;overflow-wrap:anywhere}
.tile-go{white-space:nowrap;flex:0 0 auto}
.tile:hover,.tile:focus-visible{background:linear-gradient(158deg,#1e2664 0%,#171f52 100%);color:var(--txt)}
.metric{min-width:0}
.metric-k,.metric-s{white-space:normal;overflow-wrap:anywhere}
.metric-s{hyphens:auto}
.protocol li{overflow-wrap:anywhere;hyphens:auto}
@media(max-width:860px){
 html{scroll-padding-top:126px}
 .tile{padding:16px;gap:8px}
 .tile-title{font-size:18px}
 .tile-desc{font-size:13.5px;line-height:1.6}
 .tile-foot{padding-top:10px}
 .tiles{grid-template-columns:1fr}
}
@media(min-width:861px) and (max-width:1100px){
 .tiles{grid-template-columns:repeat(2,minmax(0,1fr))}
}
@media print{.tile-desc{color:#000}}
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
const css=await(await fetch(base+'/assets/app.css')).text();
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};

ok(h.includes('<section class="tiles"'),'плитки в <section>, не в <nav>');
ok(!h.includes('<nav class="tiles"'),'нет <nav class="tiles">');
const tilesBlock=h.slice(h.indexOf('<section class="tiles"'),h.indexOf('</section>',h.indexOf('<section class="tiles"')));
ok(!tilesBlock.includes('<nav'),'внутри плиток нет вложенного nav');
ok((h.match(/class="tile t/g)||[]).length===8,'плиток: 8');
ok((h.match(/class="metric m/g)||[]).length===5,'метрик: 5');

const bare=css.split('\n').filter(l=>/^\s*nav(?=[\s:{\[.])/.test(l));
ok(bare.length===0,'нет глобальных правил nav (осталось: '+bare.length+')');
ok(css.includes('header nav a{flex:0 0 auto;white-space:nowrap'),'nowrap только у ссылок шапки');
ok(/\.tile-desc\{[^}]*white-space:normal/.test(css),'.tile-desc переносится');
ok(/\.tile\{[^}]*white-space:normal/.test(css),'.tile переносится');
ok(/\.tile-desc\{[^}]*overflow-wrap:anywhere/.test(css),'.tile-desc рвёт длинные слова');
ok(/\.tile-desc\{[^}]*font-family:var\(--font-body\)/.test(css),'.tile-desc — текстовый шрифт, не узкий дисплейный');
ok(css.includes('.tiles{overflow:visible'),'сетка плиток без горизонтальной прокрутки');
ok(css.includes('scroll-padding-top:104px'),'якоря учитывают высоту шапки');
ok(/\.tile-foot\{[^}]*flex-wrap:wrap/.test(css),'.tile-foot переносится на узких экранах');

const long=h.match(/<span class="tile-desc">([^<]{60,})<\/span>/g)||[];
ok(long.length===8,'все 8 описаний присутствуют целиком ('+long.length+')');

for(const p of ['/','/programs','/program9','/articles','/machines','/recipes','/lab','/calc','/glossary','/studio']){
 const r=await fetch(base+p);const t=await r.text();
 ok(r.status===200&&!/ style="/.test(t),p+' '+r.status);}
console.log(bad?'\nОШИБОК: '+bad:'\nТЕКСТ В КАРТОЧКАХ АДАПТИРОВАН: перенос, шрифт, отступы, якоря');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ИСПРАВЛЕНО: описания плиток переносятся на мобильных и в браузере ==="
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "В Chrome обновите страницу с очисткой кэша: ⓘ → Настройки сайта → Удалить данные"
