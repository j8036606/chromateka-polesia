set -e
cd ~/chromateka-polesia

# ─────────────────────────────────────────────────────────────────────────────
# ДИАГНОЗ ДВУХ FAIL:
# 1) /studio — в подвале студии никогда не было знака «©» (только служебная строка).
#    Лечим не ослаблением теста, а нормализацией: единая строка копирайта на всех страницах.
# 2) «формулы химикатов…» — тест искал точную строку ".cx-cell span{text-transform:none}",
#    а в CSS правило записано с продолжением ";letter-spacing:.12em}". Стили верны —
#    исправляем проверку: разбираем блок правила, а не сравниваем подстроку.
# ─────────────────────────────────────────────────────────────────────────────

cat > tools/fix-year.mjs <<'EOF'
import fs from 'node:fs/promises';
const COPY='© <span data-year></span> ОАО «Полесье» · Хроматека Полесья';
let pages=0,fixed=0,injected=0,copyAdded=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const path='public/'+f;
 let s=await fs.readFile(path,'utf8');
 const before=s;
 s=s.replace(/<footer\b[\s\S]*?<\/footer>/gi,foot=>{
  let t=foot;
  t=t.replace(/©\s*20\d{2}/g,'© <span data-year></span>');
  t=t.replace(/·\s*20\d{2}\s*(?=<)/g,'· <span data-year></span>');
  t=t.replace(/>\s*20\d{2}\s*</g,'><span data-year></span><');
  if(t.indexOf('©')===-1){
   t=t.replace(/<\/footer>/i,'<p class="foot-copy">'+COPY+'</p></footer>');
   copyAdded++;
  }
  if(t.indexOf('©')>-1&&t.indexOf('data-year')===-1)
   t=t.replace(/©(\s*)(?![<\d])/,'©$1<span data-year></span>');
  if(t!==foot)fixed++;
  return t;
 });
 if(!s.includes('/assets/year.js')){
  s=s.replace('</body>','<script src="/assets/year.js"></script></body>');
  injected++;
 }
 if(s!==before){await fs.writeFile(path,s,'utf8');pages++;}
}
console.log('fix-year: страниц обновлено '+pages+' · подвалов исправлено '+fixed+' · © добавлено '+copyAdded+' · year.js подключён к '+injected);
EOF

cat > tools/check-year.mjs <<'EOF'
const BASE=process.env.BASE||'http://localhost:8080';
const Y=String(new Date().getFullYear());
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text()};};
const rule=(css,sel)=>{const m=css.match(new RegExp(sel.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')+'\\{[^}]*\\}'));return m?m[0]:'';};
console.log('— автогод —');
const yjs=(await get('/assets/year.js')).text;
ok(yjs.includes('new Date().getFullYear()'),'year.js: год берётся из даты браузера');
ok(yjs.includes('el.textContent!==Y'),'year.js: защита от мутационного цикла');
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
 ok(foot.includes('©'),p+' — знак «©» присутствует');
 ok(!/ style="/.test(r.text),p+' — без inline-стилей (CSP)');
}
const studio=(await get('/studio')).text;
const sf=(studio.match(/<footer\b[\s\S]*?<\/footer>/i)||[''])[0];
ok(sf.includes('foot-copy')&&sf.includes('©')&&sf.includes('data-year'),'студия: единая строка копирайта добавлена');
console.log('— полировка пульта —');
const css=(await get('/assets/app.css')).text;
const cxSpan=rule(css,'.cx-cell span');
ok(/text-transform:\s*none/.test(cxSpan),'формулы химикатов не приводятся к капсу');
ok(/letter-spacing/.test(cxSpan),'подписи ячеек保留了 разрядку');
ok(/display:\s*grid/.test(rule(css,'.cx-actions')),'кнопки пульта выровнены сеткой');
ok(/align-items:\s*start/.test(rule(css,'.console-body')),'пульт без пустоты справа');
ok(css.includes('.foot-copy'),'стиль строки копирайта на месте');
const hero=(await get('/assets/hero.js')).text;
ok(hero.includes('markRow'),'график: подписи плато в два яруса');
ok(hero.includes('<title>'),'график: подсказки по плато');
console.log('— целостность проекта —');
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
console.log(bad?'ПРОВАЛЕНО ПРОВЕРОК: '+bad:'ГОТОВО: © и год автоматические на всех страницах, полировка пульта применена');
process.exit(bad?1:0);
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='tools/check-year.mjs';
let s=fs.readFileSync(f,'utf8');
s=s.replace('подписи ячеек保留了 разрядку','подписи ячеек сохраняют разрядку');
fs.writeFileSync(f,s);
console.log('OK   check-year.mjs: формулировка проверки приведена к русскому языку');
NODEEOF

cat >> public/assets/app.css <<'EOF'
/* Единая строка копирайта в подвале всех страниц */
.foot-copy{margin:6px 0 0;font-size:12.5px;color:var(--dim)}
.foot-copy [data-year]{font-variant-numeric:tabular-nums}
EOF

echo "--- первый проход fix-year ---"
node tools/fix-year.mjs
echo "--- второй проход (проверка идемпотентности: должно быть 0 обновлений) ---"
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
  echo "=== ГОТОВО: © и год определяются автоматически (сейчас $(date +%Y)), оба FAIL закрыты ==="
else
  echo "=== ЕСТЬ ЗАМЕЧАНИЯ (код $RES) — пришлите строки FAIL выше ==="
fi
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Пересборка: npm run build   (fix-year идёт последним и нормализует подвалы)"
echo "Только подвалы: npm run year"
echo "Кэш браузера: ⓘ → Настройки сайта → Удалить данные"
