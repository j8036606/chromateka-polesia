set -e
cd ~/chromateka-polesia

echo "ДИАГНОЗ: node - (stdin) в Node 24 исполняется как CommonJS — top-level await/import там запрещены."
echo "Поэтому финальная проверка падала (SyntaxError), а kill \$SRV не выполнялся — оставались фоновые серверы."
echo "ЛЕЧЕНИЕ: проверка вынесена в настоящий ES-модуль tools/smoke.mjs + добавлена пр.12 в pdata/поиск."
echo ""

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/pdata.js';
let s=fs.readFileSync(f,'utf8');
if(s.includes("export const P12=")){console.log('• pdata.js: пр.12 уже есть');}
else{
 const anchor='export const PROGRAMS=[P6ORIG,P6,P10,P9ORIG,P9];';
 if(!s.includes(anchor)){console.log('FAIL pdata.js: якорь PROGRAMS не найден');process.exit(1);}
 const block=[
  "export const P12=JSON.parse(JSON.stringify(P10));",
  "P12.id='p12';P12.name='Программа 12 · тёмный (исправленная)';P12.tone='dark';",
  "const OV12={4:[70,2,15],8:[60,2,15],12:[60,2,15],15:[60,0,15],18:[60,0,5],21:[60,0,60],24:[40,3,15],28:[50,3,15],32:[98,2,20],36:[90,2,10],41:[40,3,15],44:[40,3,15]};",
  "const DOSE12={14:35,17:20,20:30};",
  "P12.steps=P12.steps.map(t=>{",
  " if(t[0]==='T'&&OV12[t[1]]){const v=OV12[t[1]];return['T',t[1],v[0],v[1],v[2],t[5]];}",
  " if(t[0]==='D'&&DOSE12[t[1]])return['D',t[1],t[2],DOSE12[t[1]],t[4],0,t[6],t[7]];",
  " return t;});",
  "P12.pb[8]=[60,60,0.1,'salt'];",
  "export const PROGRAMS=[P6ORIG,P6,P10,P9ORIG,P9,P12];"
 ].join('\n');
 s=s.replace(anchor,block);
 fs.writeFileSync(f,s);
 console.log('OK   pdata.js: добавлена пр.12 (46 шагов) в PROGRAMS');
}
const bf='tools/build-programs.mjs';
let b=fs.readFileSync(bf,'utf8');
if(b.includes('const P12=JSON.parse(JSON.stringify(P10));')){
 const start=b.indexOf('const P12=JSON.parse(JSON.stringify(P10));');
 const endMark="P12.pb[8]=[60,60,0.1,'salt'];";
 const end=b.indexOf(endMark);
 if(end<0){console.log('FAIL build-programs: конец блока пр.12 не найден');process.exit(1);}
 b=b.slice(0,start)+b.slice(end+endMark.length);
 b=b.replace("import {P6,P10,P9,norm,CHEM} from '../public/assets/pdata.js';","import {P6,P10,P12,P9,norm,CHEM} from '../public/assets/pdata.js';");
 fs.writeFileSync(bf,b);
 console.log('OK   build-programs: пр.12 берётся из pdata (единый источник правды)');
} else console.log('• build-programs: уже использует общий pdata');
NODEEOF

cat > tools/smoke.mjs <<'EOF'
import {PROGRAMS} from '../public/assets/pdata.js';
import {validate,DEFAULTS} from '../public/assets/validate.js';
import * as ED from '../public/assets/editor.js';
const BASE=process.env.BASE||'http://localhost:8080';
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text()};};
console.log('— индекс поиска —');
const idx=JSON.parse((await get('/assets/search-index.json')).text);
ok(Array.isArray(idx)&&idx.length>=260,'записей в индексе: '+idx.length);
const kinds=[...new Set(idx.map(r=>r.kind))];
ok(kinds.length>=9,'типов записей: '+kinds.length+' → '+kinds.join(', '));
const steps=idx.filter(r=>r.kind==='Шаг');
ok(steps.length===182,'шагов в индексе: '+steps.length+' (ожидается 182)');
ok(idx.some(r=>r.url.includes('?s=014#p9')),'глубокая ссылка на шаг 014 пр.9');
ok(idx.some(r=>r.url.includes('#p12')),'пр.12 присутствует в индексе');
console.log('— программы и валидатор —');
const want={p6:38,p10:46,p12:46,p9:52};
for(const p of PROGRAMS){
 const f=validate(p,DEFAULTS);
 console.log('     '+p.id+': '+p.steps.length+' шагов, '+f.length+' замечаний ('+f.filter(x=>x.sev==='error').length+' критичных)');
 if(want[p.id]){ok(p.steps.length===want[p.id],p.id+' шагов '+p.steps.length);}
 if(p.id==='p9'||p.id==='p12'||p.id==='p6'||p.id==='p10')ok(f.length===0,p.id+' — исправленная версия без замечаний');
}
console.log('— рендер модулей студии —');
const ctx={ui:{q:''},sel:new Set(),cfg:DEFAULTS,store:PROGRAMS,catKind:'dyes',catSort:'name',noteTag:'',cmpIdx:1,
 calc:{tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},
 prog:()=>PROGRAMS.find(p=>p.id==='p9'),findings:()=>validate(PROGRAMS.find(p=>p.id==='p9'),DEFAULTS),selector:()=>'<select></select>'};
for(const [n,fn] of [['Редактор',()=>ED.renderEditor(ctx)],['Графики',()=>ED.renderGraphs(ctx)],['Калькулятор',()=>ED.renderCalc(ctx)+ED.calcOut(ctx.calc)]]){
 try{const o=fn();ok(typeof o==='string'&&o.length>400,n+' рендерится ('+o.length+' симв.)');}
 catch(e){bad++;console.log('FAIL '+n+': '+e.message);}
}
const calc=ED.calcOut(ctx.calc);
ok(calc.includes('64')&&calc.includes('1 : 8.0'),'калькулятор: соль 64 кг, модуль 1:8');
console.log('— шрифты —');
const fc=(await get('/assets/fonts.css')).text;
const faces=(fc.match(/@font-face/g)||[]).length;
ok(faces>=6,'@font-face правил: '+faces);
ok(fc.includes('unicode-range'),'субсеты cyrillic/latin');
for(const f of ['oswald-cyrillic.woff2','manrope-cyrillic.woff2','jetbrains-mono-cyrillic.woff2']){
 const r=await fetch(BASE+'/assets/fonts/'+f);
 ok(r.status===200,f+' → '+r.status+' '+Math.round((await r.arrayBuffer()).byteLength/1024)+' КБ');
}
console.log('— палитра поиска и пульт —');
const pal=(await get('/assets/palette.js')).text;
ok(pal.includes('showModal'),'палитра: <dialog> showModal');
ok(pal.includes('ArrowDown')&&pal.includes('ArrowUp'),'палитра: навигация стрелками');
ok(pal.includes("e.key.toLowerCase()==='k'"),'палитра: вызов Ctrl+K');
ok(pal.includes('search-index.json'),'палитра: загружает индекс');
const hero=(await get('/assets/hero.js')).text;
ok(hero.includes('function facts(m)'),'пульт: один расчёт на кадр');
ok(hero.includes("set('tone'"),'пульт: вывод названия тона');
ok(hero.includes('requestAnimationFrame'),'пульт: перерисовка через rAF');
ok(hero.includes('function clamp()'),'пульт: ограничение диапазонов');
const css=(await get('/assets/app.css')).text;
ok(css.includes('.prog-sec{content-visibility:visible'),'якоря программ не смещаются');
ok(css.includes('animation-timeline:scroll('),'scroll-driven акцент шапки');
ok(css.includes('@starting-style'),'современные входные анимации');
ok(css.includes('--font-brand'),'фирменный шрифтовой стек');
console.log('— страницы —');
for(const p of ['/','/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin']){
 const r=await get(p);
 ok(r.status===200&&!/ style="/.test(r.text),p+' '+r.status+' без inline-стилей');
 ok(r.text.includes('class="cmdk"'),p+' — поиск в шапке');
 ok(r.text.includes('ОАО «ПОЛЕСЬЕ»'),p+' — фирменная шапка');
}
const home=(await get('/')).text;
ok(home.includes('polesie-emblem.svg'),'главная: фавикон-эмблема');
ok(home.includes('id="console"'),'главная: пульт крашения');
const prog=(await get('/programs')).text;
for(const id of ['p6','p10','p12','p9']){
 const part=prog.split('<section class="prog-sec" id="'+id+'"')[1]||'';
 const n=(part.split('<section class="prog-sec"')[0].match(/data-step=/g)||[]).length;
 ok(n===want[id],'programs.html '+id+': '+n+' шагов');
}
console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nВСЁ РАБОТАЕТ: 4 программы, 182 шага, поиск Ctrl+K, шрифты, пульт');
process.exit(bad?1:0);
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts.smoke='node tools/smoke.mjs';
j.scripts.test='node tools/check.mjs && node tools/verify.mjs && node tools/smoke.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('OK   package.json: добавлены npm run smoke и npm run test');
NODEEOF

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
  echo "=== ПРОВЕРКА ПРОЙДЕНА: фоновых серверов не осталось ==="
else
  echo "=== ЕСТЬ ЗАМЕЧАНИЯ (код $RES) — пришлите строки FAIL выше ==="
fi
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Поиск: Ctrl+K или / ; переход к шагу: /programs?s=014#p9"
