set -e
cd ~/chromateka-polesia
mkdir -p tools public/assets

# ─────────────────────────────────────────────────────────────────────────────
# 1. Автогод: единый источник истины — текущий год браузера.
#    Заполняет [data-year], заменяет вписанные вручную 20xx в подвале,
#    гарантирует год после «©». Идемпотентно, без мутационных циклов.
# ─────────────────────────────────────────────────────────────────────────────
cat > public/assets/year.js <<'EOF'
/* Хроматека Полесья — автоматический год в подвале.
   Работает на всех страницах, включая динамически перерисованные подвалы. */
(function(){
 var Y=String(new Date().getFullYear());
 var FOOT='footer,.site-foot,.foot,#footer';
 var pend=false;
 function fill(){
  document.querySelectorAll('[data-year]').forEach(function(el){
   if(el.textContent!==Y)el.textContent=Y;
  });
  document.querySelectorAll(FOOT).forEach(function(f){
   var w=document.createTreeWalker(f,NodeFilter.SHOW_TEXT,null),n,edits=[];
   while((n=w.nextNode())){
    if(n.parentElement&&n.parentElement.hasAttribute('data-year'))continue;
    if(/\b20\d{2}\b/.test(n.nodeValue))edits.push(n);
   }
   edits.forEach(function(t){
    var next=t.nodeValue.replace(/\b20\d{2}\b/g,Y);
    if(next!==t.nodeValue)t.nodeValue=next;
   });
   if(f.textContent.indexOf('\u00A9')>-1&&!f.querySelector('[data-year]')){
    var span=document.createElement('span');span.setAttribute('data-year','');span.textContent=Y;
    var tw=document.createTreeWalker(f,NodeFilter.SHOW_TEXT,null),t2;
    while((t2=tw.nextNode())){
     var i=t2.nodeValue.indexOf('\u00A9');
     if(i>-1){
      var after=t2.splitText(i+1);
      after.parentNode.insertBefore(span,after);
      break;
     }
    }
   }
  });
 }
 function schedule(){if(pend)return;pend=true;requestAnimationFrame(function(){pend=false;fill();});}
 fill();
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',fill);
 addEventListener('pageshow',schedule);
 if('MutationObserver' in window){
  new MutationObserver(function(ms){
   for(var i=0;i<ms.length;i++){
    var m=ms[i];
    if(m.type==='childList'&&m.addedNodes.length){schedule();return;}
   }
  }).observe(document.documentElement,{childList:true,subtree:true});
 }
})();
EOF

# ─────────────────────────────────────────────────────────────────────────────
# 2. Пост-обработка HTML: убираем вписанные годы, ставим data-year, подключаем year.js
# ─────────────────────────────────────────────────────────────────────────────
cat > tools/fix-year.mjs <<'EOF'
import fs from 'node:fs/promises';
let pages=0,fixed=0,injected=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const path='public/'+f;
 let s=await fs.readFile(path,'utf8');
 const before=s;
 s=s.replace(/<footer\b[\s\S]*?<\/footer>/gi,foot=>{
  let t=foot;
  t=t.replace(/©\s*20\d{2}/g,'© <span data-year></span>');
  t=t.replace(/·\s*20\d{2}\s*(?=<)/g,'· <span data-year></span>');
  t=t.replace(/>\s*20\d{2}\s*</g,'><span data-year></span><');
  if(t.includes('©')&&!t.includes('data-year'))t=t.replace(/©(\s*)(?![<\d])/,'©$1<span data-year></span>');
  if(t!==foot)fixed++;
  return t;
 });
 if(!s.includes('/assets/year.js')){
  s=s.replace('</body>','<script src="/assets/year.js"></script></body>');
  injected++;
 }
 if(s!==before){await fs.writeFile(path,s,'utf8');pages++;}
}
console.log('fix-year: страниц обновлено '+pages+' · подвалов исправлено '+fixed+' · year.js подключён к '+injected);
EOF

# ─────────────────────────────────────────────────────────────────────────────
# 3. Точечная полировка интерфейса по скриншоту (без слома существующих стилей)
#    · «СОЛЬ NACL» → корректное «Соль NaCl» (химическая формула не капсом)
#    · выравнивание ячеек пульта и плотность левой панели (убирает пустоту справа)
#    · подписи плато на графике в два яруса + всплывающие подсказки
# ─────────────────────────────────────────────────────────────────────────────
cat >> public/assets/app.css <<'EOF'
/* Полировка пульта и подвала: химические формулы, ритм ячеек, плотность панели */
.cx-cell span{text-transform:none;letter-spacing:.12em}
.cx-cell{display:flex;flex-direction:column;min-height:98px}
.cx-cell b{font-size:22px;line-height:1.16;overflow-wrap:anywhere}
.cx-cell i{margin-top:auto;padding-top:4px}
.cx-out{align-items:stretch}
.console-body{align-items:start}
.cx-group{margin-bottom:12px}
.cx-row{margin-bottom:9px}
.cx-actions{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:7px}
.cx-actions .btn{width:100%}
.cx-stage{padding-bottom:16px}
.cx-svg text{paint-order:stroke fill}
footer [data-year]{font-variant-numeric:tabular-nums}
@media(max-width:860px){
 .cx-cell{min-height:88px}
 .cx-cell b{font-size:20px}
 .cx-actions{grid-template-columns:repeat(2,minmax(0,1fr))}
}
@media print{.cx-actions{display:none}}
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/hero.js';
let s=fs.readFileSync(f,'utf8'),hit=0;
const anchor="let area='M'+sx(0)+' '+sy(20),line='',marks='',flow='';";
if(s.includes(anchor)&&!s.includes('markRow')){
 s=s.replace(anchor,anchor+"\n let markRow=0;");hit++;
}
const oldMark="   if(s.x1-s.x0>total*0.045){const cx=sx((s.x0+s.x1)/2);\n    marks+='<text x=\"'+cx+'\" y=\"'+(sy(s.t0)-9)+'\" font-size=\"10.5\" fill=\"#eef0ff\" text-anchor=\"middle\" font-family=\"monospace\">'+s.t0+'°/'+Math.round(s.x1-s.x0)+'′</text><circle cx=\"'+cx+'\" cy=\"'+sy(s.t0)+'\" r=\"3\" fill=\"'+s.color+'\"/>';}";
const newMark="   if(s.x1-s.x0>total*0.05){const cx=sx((s.x0+s.x1)/2),row=(markRow++)%2,yy=sy(s.t0)-(row?23:9);\n    marks+='<line x1=\"'+cx+'\" y1=\"'+(sy(s.t0)-4)+'\" x2=\"'+cx+'\" y2=\"'+(yy+3)+'\" stroke=\"#ffffff2e\" stroke-width=\"1\"/>'\n     +'<text x=\"'+cx+'\" y=\"'+yy+'\" font-size=\"10.5\" fill=\"#eef0ff\" text-anchor=\"middle\" font-family=\"monospace\">'+s.t0+'°/'+Math.round(s.x1-s.x0)+'′</text>'\n     +'<circle cx=\"'+cx+'\" cy=\"'+sy(s.t0)+'\" r=\"3.2\" fill=\"'+s.color+'\"><title>'+s.name+' · '+s.t0+' °C · '+Math.round(s.x1-s.x0)+' мин</title></circle>';}";
if(s.includes(oldMark)){s=s.replace(oldMark,newMark);hit++;}
else if(!s.includes('markRow')) console.log('• hero.js: блок подписей не найден — пропускаю (проект не ломается)');
if(hit){fs.writeFileSync(f,s);console.log('OK   hero.js: подписи плато в два яруса + подсказки ('+hit+' правок)');}
else console.log('• hero.js: уже отполирован');
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
if(!j.scripts.build.includes('fix-year')){
 j.scripts.build=j.scripts.build+' && node tools/fix-year.mjs';
 fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
 console.log('OK   build: добавлен tools/fix-year.mjs в конец сборки');
}else console.log('• build: fix-year уже в цепочке');
j.scripts.year='node tools/fix-year.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
NODEEOF

# ─────────────────────────────────────────────────────────────────────────────
# 4. Проверка (настоящий ES-модуль, без top-level await в stdin)
# ─────────────────────────────────────────────────────────────────────────────
cat > tools/check-year.mjs <<'EOF'
import fs from 'node:fs/promises';
const BASE=process.env.BASE||'http://localhost:8080';
const Y=String(new Date().getFullYear());
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text()};};
const yjs=(await get('/assets/year.js')).text;
ok(yjs.includes('new Date().getFullYear()'),'year.js: год берётся из даты браузера');
ok(yjs.includes("el.textContent!==Y"),'year.js: защита от мутационного цикла');
ok(yjs.includes('MutationObserver'),'year.js: работает с динамическим подвалом');
ok(yjs.includes('splitText'),'year.js: гарантирует год после «©»');
const pages=['/','/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin','/offline.html'];
for(const p of pages){
 const r=await get(p);
 if(r.status!==200){bad++;console.log('FAIL '+p+' '+r.status);continue;}
 ok(r.text.includes('/assets/year.js'),p+' — year.js подключён');
 const foot=(r.text.match(/<footer\b[\s\S]*?<\/footer>/i)||[''])[0];
 if(!foot){console.log('• '+p+' — подвала нет, пропуск');continue;}
 ok(foot.includes('data-year'),p+' — подвал использует data-year');
 ok(!/\b20\d{2}\b/.test(foot.replace(/<[^>]*>/g,'')),p+' — в подвале нет вписанного года');
 ok(foot.includes('©'),p+' — знак «©» сохранён');
 ok(!/ style="/.test(r.text),p+' — без inline-стилей (CSP)');
}
const css=(await get('/assets/app.css')).text;
ok(css.includes('.cx-cell span{text-transform:none}'),'формулы химикатов не приводятся к капсу');
ok(css.includes('.cx-actions{display:grid'),'кнопки пульта выровнены сеткой');
ok(css.includes('.console-body{align-items:start}'),'пульт без пустоты справа');
const hero=(await get('/assets/hero.js')).text;
ok(hero.includes('markRow'),'график: подписи плато в два яруса');
ok(hero.includes('<title>'),'график: подсказки по плато');
const home=(await get('/')).text;
ok(home.includes('ОАО «ПОЛЕСЬЕ»'),'фирменная шапка сохранена');
ok(home.includes('id="console"'),'пульт крашения сохранён');
ok((home.match(/class="tile t/g)||[]).length===8,'8 плиток разделов на месте');
const PD=await import('../public/assets/pdata.js');
const VA=await import('../public/assets/validate.js');
let total=0;
for(const p of PD.PROGRAMS){
 const f=VA.validate(p,VA.DEFAULTS);total+=p.steps.length;
 if(['p6','p10','p12','p9'].includes(p.id))ok(f.length===0,p.id+' — '+p.steps.length+' шагов, замечаний нет');
}
ok(total>=182,'суммарно шагов: '+total);
console.log('\nТекущий год системы: '+Y);
console.log(bad?'ПРОВАЛЕНО ПРОВЕРОК: '+bad:'ГОТОВО: год определяется автоматически, полировка пульта применена');
process.exit(bad?1:0);
EOF

node tools/fix-year.mjs
node tools/check.mjs
node tools/verify.mjs

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
trap 'kill $SRV 2>/dev/null || true' EXIT
sleep 2

node tools/check-year.mjs
RES=$?
if [ -f tools/smoke.mjs ]; then node tools/smoke.mjs || RES=$?; fi

kill $SRV 2>/dev/null || true
trap - EXIT
echo ""
if [ "$RES" = "0" ]; then
  echo "=== ГОТОВО: © и год в подвале определяются автоматически (сейчас $(date +%Y)) ==="
else
  echo "=== ЕСТЬ ЗАМЕЧАНИЯ (код $RES) — пришлите строки FAIL выше ==="
fi
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Пересборка: npm run build   (fix-year выполняется последним и лечит подвалы)"
echo "Только год: npm run year"
echo "Кэш браузера: ⓘ → Настройки сайта → Удалить данные"
