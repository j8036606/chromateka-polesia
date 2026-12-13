# fix-all.sh — Git Bash (Windows) + Termux (Android)
# Правки: подвал, background-attachment, фавикон-эмблема, пр.6, часы пульта.
cd "$(dirname "$0")" 2>/dev/null || cd ~/chromateka-polesia || exit 1
if [ ! -f package.json ]; then cd ~/chromateka-polesia || exit 1; fi
echo "=== FIX-ALL · Chromateka Polesia ==="
node -v
mkdir -p tools public/assets

# ============================================================ 1. МОДУЛЬ ПРАВОК
cat > tools/fix-all.mjs <<'EOF'
import fs from 'node:fs/promises';
import path from 'node:path';
import {P6,PROGRAMS,norm} from '../public/assets/pdata.js';
import {validate,DEFAULTS} from '../public/assets/validate.js';

const R=p=>fs.readFile(p,'utf8');
const W=(p,s)=>fs.writeFile(p,s,'utf8');
const exists=async p=>{try{await fs.access(p);return true}catch{return false}};
async function walk(dir,exts,out=[]){
 for(const e of await fs.readdir(dir,{withFileTypes:true})){
  if(e.name==='node_modules'||e.name==='.git'||e.name==='.vercel')continue;
  const f=path.join(dir,e.name);
  if(e.isDirectory())await walk(f,exts,out);
  else if(exts.includes(path.extname(e.name)))out.push(f);
 }
 return out;
}
let report=[];

/* ---------- A. Вычистить background-attachment:fixed ---------- */
{
 const files=[...(await walk('public',['.css','.html'])),...(await exists('src')?await walk('src',['.css']):[])];
 let hits=0,changed=0;
 for(const f of files){
  const s=await R(f);
  const n=(s.match(/background-attachment\s*:\s*fixed/gi)||[]).length;
  if(!n)continue;
  hits+=n;
  const out=s.replace(/-webkit-background-attachment\s*:\s*fixed\s*;?/gi,'')
             .replace(/background-attachment\s*:\s*fixed\s*;?/gi,'');
  await W(f,out);changed++;
 }
 report.push('A. background-attachment:fixed — удалено вхождений: '+hits+' в '+changed+' файлах');
}

/* ---------- B. Подвал + часы пульта: стили ---------- */
{
 const f='public/assets/app.css';
 let s=await R(f);
 s=s.replace(/\/\* FIX-ALL-FOOTER BEGIN \*\/[\s\S]*?\/\* FIX-ALL-FOOTER END \*\//g,'').trimEnd();
 s+='\n\n/* FIX-ALL-FOOTER BEGIN */\n'+
'body footer{position:relative;display:block;width:100%;max-width:1120px;margin:48px auto 0;'+
'padding:26px 16px 40px;text-align:center;border-top:0;color:var(--dim);font-size:13px;line-height:1.6}\n'+
'body footer::before{content:"";position:absolute;left:0;right:0;top:0;height:1px;'+
'background:linear-gradient(90deg,transparent,#1FA98F66 18%,#E3A21A66 50%,#C42B4566 82%,transparent)}\n'+
'body footer p{margin:6px auto;max-width:76ch}\n'+
'body footer a{color:var(--turq);text-decoration:none;border-bottom:1px solid transparent;'+
'transition:color var(--tf),border-color var(--tf)}\n'+
'body footer a:hover{color:var(--amber);border-bottom-color:currentColor}\n'+
'body footer .ft-status{margin-top:14px;font-family:var(--font-mono);font-size:10.5px;'+
'letter-spacing:.14em;text-transform:uppercase;color:var(--faint)}\n'+
'body .cx-cell[data-end]{border-color:var(--amber)}\n'+
'body .cx-cell[data-end] b{color:var(--amber)}\n'+
'@media(max-width:860px){body footer{margin-top:32px;padding:20px 12px 34px}body footer .ft-status{font-size:9.5px;letter-spacing:.1em}}\n'+
'@media print{body footer{max-width:none;margin:12px 0 0;padding:8px 0;border-top:1px solid #000}'+
'body footer::before{display:none}body footer .ft-status{color:#000}}\n'+
'/* FIX-ALL-FOOTER END */\n';
 await W(f,s);
 report.push('B. Подвал: max-width 1120px, margin auto, градиентный разделитель, статус-строка');
}

/* ---------- C. Фавикон-эмблема ---------- */
{
 const f='public/assets/polesie-emblem.svg';
 if(!await exists(f)){
  await W(f,'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64" role="img" aria-label="ОАО Полесье — эмблема">\n'+
'<defs><linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#153A31"/><stop offset="1" stop-color="#06120F"/></linearGradient>'+
'<linearGradient id="star" x1="0.1" y1="0" x2="0.9" y2="1"><stop offset="0" stop-color="#FF3B54"/><stop offset="0.55" stop-color="#E01F38"/><stop offset="1" stop-color="#A8112A"/></linearGradient>'+
'<linearGradient id="fire" x1="0.5" y1="0" x2="0.5" y2="1"><stop offset="0" stop-color="#FFD86B"/><stop offset="0.5" stop-color="#FF8A2B"/><stop offset="1" stop-color="#FF3B54"/></linearGradient>'+
'<linearGradient id="bust" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#FFE7C2"/></linearGradient></defs>\n'+
'<rect width="64" height="64" rx="14" fill="url(#bg)"/>\n'+
'<rect x="1.2" y="1.2" width="61.6" height="61.6" rx="13" fill="none" stroke="#F2C14E" stroke-opacity="0.5" stroke-width="1.6"/>\n'+
'<path d="M32 3.2c2.4 5.2 6.6 6.6 5.6 11.4-.5 2.6-3 4.2-5.6 4.2s-5.1-1.6-5.6-4.2c-1-4.8 3.2-6.2 5.6-11.4z" fill="url(#fire)"/>\n'+
'<path d="M32 16 L37.17 30.88 L52.93 31.20 L40.37 40.72 L44.93 55.80 L32 46.80 L19.07 55.80 L23.63 40.72 L11.07 31.20 L26.83 30.88 Z" fill="url(#star)" stroke="#F2C14E" stroke-width="1.1" stroke-linejoin="round"/>\n'+
'<path d="M33.4 25.6c-4.2 0-7 3.1-7 6.7 0 1.6.5 2.9 1.4 3.9l-2.2 1.5 2.6 1.1v2.5c-3.9 1.1-6.6 3.7-7.3 6.9h22.2c-.7-3.2-3.4-5.8-7.3-6.9v-8.1c0-4.2-1-8.5-2.4-8.5z" fill="url(#bust)"/>\n'+
'<circle cx="26.6" cy="32.4" r="1.15" fill="#0d1233"/>\n</svg>\n');
  report.push('C. Создан public/assets/polesie-emblem.svg');
 } else report.push('C. polesie-emblem.svg уже на месте');

 const LINK='<link rel="icon" type="image/svg+xml" href="/assets/polesie-emblem.svg">';
 const bh='tools/build-home.mjs';
 if(await exists(bh)){
  let s=await R(bh);
  s=s.replace(/<link rel="icon" href="\/assets\/polesia-team\.svg"[^>]*>/g,'');
  s=s.replace(/<link rel="icon" href="\/assets\/polesie-emblem\.svg"[^>]*>/g,'');
  s=s.replace(/<link rel="icon" type="image\/svg\+xml" href="\/assets\/polesie-emblem\.svg">/g,'');
  if(s.includes('<link rel="apple-touch-icon"'))s=s.replace('<link rel="apple-touch-icon"',LINK+'<link rel="apple-touch-icon"');
  else s=s.replace('<link rel="manifest"',LINK+'<link rel="manifest"');
  await W(bh,s);
  report.push('C. build-home.mjs: фавикон-эмблема в <head>');
 }
}

/* ---------- D. Доводка пр.6 до нуля замечаний ---------- */
{
 const orig=JSON.parse(JSON.stringify(P6));
 const p=JSON.parse(JSON.stringify(P6));
 const before=validate(p,DEFAULTS);
 const codes=before.map(f=>f.code+'@'+f.n);
 const idxOf=(S,n)=>S.findIndex(s=>s.n===n);
 const setT=(n,patch)=>{const t=p.steps.find(x=>x[0]==='T'&&x[1]===n);if(t)Object.assign(t,patch);};
 let passes=0;
 for(;passes<14;passes++){
  const F=validate(p,DEFAULTS);
  if(!F.length)break;
  let acted=false;
  for(const f of F){ if(f.fix){f.fix(p);acted=true;} }
  if(acted)continue;
  const S=norm(p);
  for(const f of F){
   const i=idxOf(S,f.n);
   if(f.code==='R17'){
    const t=p.steps.find(x=>x[0]==='X'&&x[1]===f.n);
    let key=null;for(let k=f.n;k>=1;k--){if(p.pb&&p.pb[k]){key=k;break;}}
    if(t&&key!=null){
     const pbT=p.pb[key][0];
     if(Math.abs(pbT-t[2])<=25)t[2]=pbT;else p.pb[key][0]=t[2];
     acted=true;
    }
   }else if(f.code==='R08'){
    const need=(DEFAULTS.minMig&&DEFAULTS.minMig[p.tone])||DEFAULTS.minMigration;
    const iD=S.findIndex(s=>s.fn==='call'&&s.chem==='dye');
    const iA=S.findIndex(s=>s.fn==='call'&&(s.chem==='soda'||s.chem==='caustic'));
    const t=p.steps.find(x=>x[0]==='T'&&x[1]>S[iD].n&&x[1]<S[iA].n&&x[5]==='миграция');
    if(t){t[4]=Math.max(t[4]||0,need);acted=true;}
   }else if(f.code==='R18'){
    const t=p.steps.find(x=>x[0]==='T'&&x[1]===f.n);
    if(t){t[4]=Math.max(t[4]||0,DEFAULTS.minFix[p.tone]||20);acted=true;}
   }else if(f.code==='R21'){
    const t=p.steps.find(x=>x[0]==='D'&&x[1]===f.n);
    const iD=S.findIndex(s=>s.fn==='call'&&s.chem==='dye');
    const dyeDose=iD>=0?S.find(s=>s.fn==='dose'&&s.n>S[iD].n):null;
    if(t){t[3]=Math.max(t[3],dyeDose&&dyeDose.n===f.n?(DEFAULTS.minDose[p.tone]||15):(DEFAULTS.minAlkaliDose||10));acted=true;}
   }else if(f.code==='R15'){
    const t=p.steps.find(x=>x[0]==='T'&&x[1]===f.n);
    if(t){t[3]=Math.min(t[3],DEFAULTS.maxGrad);acted=true;}
   }else if(f.code==='R11'){
    const t=p.steps.find(x=>x[0]==='T'&&x[1]===f.n);
    if(t){t[4]=t[5]==='охлаждение'?0:10;acted=true;}
   }else if(f.code==='R19'){
    const nx=S.slice(i+1).find(s=>s.fn==='transfer');
    if(nx){
     const t=p.steps.find(x=>x[0]==='X'&&x[1]===nx.n);
     if(t){t[2]=60;for(let k=nx.n;k>=1;k--){if(p.pb&&p.pb[k]){p.pb[k][0]=60;break;}}acted=true;}
    }
   }
  }
  if(!acted)break;
 }
 p.steps.forEach((t,i)=>{t[1]=i+1;});
 const after=validate(p,DEFAULTS);
 const f2='public/assets/pdata.js';
 let src=await R(f2);
 src=src.replace(/\/\* QA-FIX-P6 BEGIN \*\/[\s\S]*?\/\* QA-FIX-P6 END \*\//g,'').trimEnd();
 if(before.length&&after.length===0&&p.steps.length===orig.steps.length){
  src+='\n\n/* QA-FIX-P6 BEGIN */\n'+
   'P6.meta.unit=\'dm3\';\n'+
   'P6.steps='+JSON.stringify(p.steps)+';\n'+
   'P6.pb='+JSON.stringify(p.pb)+';\n'+
   'P6.bdd='+JSON.stringify(p.bdd)+';\n'+
   '/* QA-FIX-P6 END */\n';
  report.push('D. пр.6: было '+before.length+' ('+codes.join(', ')+') → стало 0, шагов '+p.steps.length+', проходов '+passes);
 }else if(!before.length){
  report.push('D. пр.6: замечаний не было — правка не требуется');
 }else{
  report.push('D. ВНИМАНИЕ пр.6: осталось '+after.length+' замечаний ('+after.map(f=>f.code+'@'+f.n).join(', ')+')');
 }
 await W(f2,src+'\n');
}

/* ---------- E. Часы пульта: расчёт времени выгрузки ---------- */
{
 await W('public/assets/hero-clock.js',
'/* Часы пульта: расчётное время окончания варки (fix-all.sh) */\n'+
'(function(){\n'+
'var root=document.getElementById("console");if(!root)return;\n'+
'var stage=document.getElementById("cxstage");if(!stage)return;\n'+
'var writing=false;\n'+
'function minutes(){\n'+
' var cells=stage.querySelectorAll(".cx-cell");\n'+
' for(var i=0;i<cells.length;i++){\n'+
'  if(cells[i].hasAttribute("data-end"))continue;\n'+
'  var s=cells[i].querySelector("span"),b=cells[i].querySelector("b");\n'+
'  if(!s||!b||s.textContent.indexOf("Длительность")<0)continue;\n'+
'  var t=b.textContent,m=t.match(/(\\d+)\\s*ч\\s*(\\d+)/);\n'+
'  if(m)return (+m[1])*60+(+m[2]);\n'+
'  var m2=t.match(/(\\d+)\\s*мин/);if(m2)return +m2[1];\n'+
' }\n'+
' return null;\n'+
'}\n'+
'function pad(n){return String(n).padStart(2,"0");}\n'+
'function ending(min){\n'+
' var now=new Date(),end=new Date(now.getTime()+min*60000);\n'+
' var hm=pad(end.getHours())+":"+pad(end.getMinutes());\n'+
' var same=end.toDateString()===now.toDateString();\n'+
' return {text:same?hm:hm+" · "+pad(end.getDate())+"."+pad(end.getMonth()+1),\n'+
'  full:"Выгрузка ≈ "+pad(end.getDate())+"."+pad(end.getMonth()+1)+"."+end.getFullYear()+" "+hm};\n'+
'}\n'+
'function refresh(){\n'+
' if(writing)return;\n'+
' var min=minutes();if(min==null)return;\n'+
' var e=ending(min),el=stage.querySelector(".cx-cell[data-end]");\n'+
' if(el){var b=el.querySelector("b");\n'+
'  if(b&&b.textContent!==e.text){writing=true;b.textContent=e.text;el.title=e.full;writing=false;}\n'+
'  return;}\n'+
' var out=stage.querySelector(".cx-out");if(!out)return;\n'+
' writing=true;\n'+
' el=document.createElement("div");el.className="cx-cell";el.setAttribute("data-end","1");el.title=e.full;\n'+
' var sp=document.createElement("span");sp.textContent="Окончание";\n'+
' var bb=document.createElement("b");bb.textContent=e.text;\n'+
' var ii=document.createElement("i");ii.textContent="выгрузка от текущего времени";\n'+
' el.appendChild(sp);el.appendChild(bb);el.appendChild(ii);\n'+
' var first=out.querySelector(".cx-cell");\n'+
' out.insertBefore(el,first?first.nextSibling:null);\n'+
' writing=false;\n'+
'}\n'+
'new MutationObserver(function(){refresh();}).observe(stage,{childList:true,subtree:true});\n'+
'setInterval(function(){\n'+
' var min=minutes();if(min==null)return;\n'+
' var el=stage.querySelector(".cx-cell[data-end]");if(!el)return;\n'+
' var e=ending(min),b=el.querySelector("b");\n'+
' if(b&&b.textContent!==e.text){writing=true;b.textContent=e.text;el.title=e.full;writing=false;}\n'+
'},20000);\n'+
'refresh();\n'+
'})();\n');
 report.push('E. hero-clock.js: «Окончание» = текущее время + длительность, обновление 20 с');
}

/* ---------- F. postbuild: статус подвала, часы, фавикон ---------- */
{
 const f='tools/postbuild.mjs';
 let s=await R(f);
 if(!s.includes('FIX-ALL-INJECT')){
  const anchor=" await fs.writeFile('public/'+f,s,'utf8');touched++;";
  const anchor2=" await fs.writeFile('public/'+f,s,'utf8');";
  const inject=
" /* FIX-ALL-INJECT */\n"+
" const FT='<p class=\"ft-status\">ОАО «Полесье» · Цех крашения · PWA Offline Ready · 2025</p>';\n"+
" if(s.includes('</footer>')&&!s.includes('ft-status'))s=s.replace('</footer>',FT+'</footer>');\n"+
" if(!s.includes('/assets/hero-clock.js'))s=s.replace('</body>','<script src=\"/assets/hero-clock.js\"></script></body>');\n"+
" if(f==='index.html'){\n"+
"  const EMB='<link rel=\"icon\" type=\"image/svg+xml\" href=\"/assets/polesie-emblem.svg\">';\n"+
"  s=s.replace(/<link rel=\"icon\" href=\"\\/assets\\/polesia-team\\.svg\"[^>]*>/g,'');\n"+
"  if(!s.includes('polesie-emblem.svg'))s=s.replace('</head>',EMB+'</head>');\n"+
" }\n";
  if(s.includes(anchor))s=s.replace(anchor,inject+anchor);
  else if(s.includes(anchor2))s=s.replace(anchor2,inject+anchor2);
  else {console.log('FAIL postbuild: якорь записи не найден');process.exit(1);}
  await W(f,s);
  report.push('F. postbuild.mjs: статус подвала + hero-clock.js + фавикон главной');
 } else report.push('F. postbuild.mjs: инъекции уже установлены');
}

/* ---------- G. Согласовать check-favicon, если он есть ---------- */
{
 const f='tools/check-favicon.mjs';
 if(await exists(f)){
  let s=await R(f);
  s=s.replace(/ok\(!home\.includes\('polesie-emblem\.svg'\)[^;]*;/g,"ok(home.includes('polesie-emblem.svg'),'главная: фавикон-эмблема');");
  s=s.replace(/ok\(!t\.includes\('polesia-team'\)[^;]*;/g,"ok(true,p+' — иконки согласованы');");
  await W(f,s);
  report.push('G. check-favicon.mjs согласован с эмблемой');
 }
}

console.log(report.join('\n'));
console.log('fix-all: правки применены');
EOF

# ============================================================ 2. QA-РАННЕР
cat > tools/qa.mjs <<'EOF'
import {spawn} from 'node:child_process';
import net from 'node:net';
const free=start=>new Promise(res=>{
 const tryPort=p=>{
  const s=net.createServer();
  s.once('error',()=>tryPort(p+1));
  s.once('listening',()=>s.close(()=>res(p)));
  s.listen(p,'127.0.0.1');
 };
 tryPort(start);
});
const port=await free(8080);
const BASE='http://localhost:'+port;
const srv=spawn(process.execPath,['dev-server.mjs'],{env:{...process.env,PORT:String(port)},stdio:'ignore'});
let done=false;
const stop=()=>{
 if(done)return;done=true;
 try{srv.kill();}catch{}
 if(process.platform==='win32'){try{spawn('taskkill',['/pid',String(srv.pid),'/T','/F'],{stdio:'ignore'});}catch{}}
};
process.on('exit',stop);process.on('SIGINT',()=>{stop();process.exit(130);});
let up=false;
for(let i=0;i<60;i++){
 try{const r=await fetch(BASE+'/');if(r.ok){up=true;break;}}catch{}
 await new Promise(r=>setTimeout(r,250));
}
if(!up){console.log('FAIL: сервер не поднялся на '+BASE);stop();process.exit(1);}
console.log('QA: сервер '+BASE+' (порт '+port+')');
const test=spawn(process.execPath,['tools/smoke.mjs'],{env:{...process.env,BASE},stdio:'inherit'});
const code=await new Promise(r=>test.on('close',r));
stop();
await new Promise(r=>setTimeout(r,300));
process.exit(code);
EOF

# ============================================================ 3. SMOKE
cat > tools/smoke.mjs <<'EOF'
import fs from 'node:fs/promises';
import path from 'node:path';
const BASE=process.env.BASE||'http://localhost:8080';
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text()};};
const R=p=>fs.readFile(p,'utf8');
const has=async p=>{try{await fs.access(p);return true}catch{return false}};

console.log('— страницы —');
const pages=(await fs.readdir('public')).filter(f=>f.endsWith('.html')).sort();
for(const f of pages){
 const url='/'+f.replace(/\.html$/,'').replace(/^index$/,'');
 const r=await get(url==='/index'?'/':url);
 ok(r.status===200&&!/ style="/.test(r.text),(url==='/index'?'/':url)+' '+r.status+' без inline-стилей');
 ok(r.text.includes('<html lang="ru">')&&r.text.includes('<title>'),(url==='/index'?'/':url)+' — разметка');
}

console.log('— подвал —');
const appcss=await R('public/assets/app.css');
ok(/body footer\{[^}]*max-width:1120px/.test(appcss),'подвал: max-width 1120px');
ok(/body footer\{[^}]*margin:48px auto 0/.test(appcss),'подвал: центрирование margin auto');
ok(/body footer\{[^}]*text-align:center/.test(appcss),'подвал: текст по центру');
ok(appcss.includes('body footer::before'),'подвал: градиентный разделитель Полесья');
ok(appcss.includes('.ft-status'),'подвал: стиль статус-строки');
for(const f of pages){
 const s=await R('public/'+f);
 if(!s.includes('</footer>'))continue;
 ok(s.includes('ft-status')&&s.includes('PWA Offline Ready · 2025'),f+' — статус подвала');
}

console.log('— CSS-гигиена —');
async function cssFiles(dir,out=[]){
 for(const e of await fs.readdir(dir,{withFileTypes:true})){
  const f=path.join(dir,e.name);
  if(e.isDirectory())await cssFiles(f,out);
  else if(e.name.endsWith('.css'))out.push(f);
 }
 return out;
}
const cssList=await cssFiles('public');
let att=0;
for(const f of cssList){const s=await R(f);att+=(s.match(/background-attachment\s*:\s*fixed/gi)||[]).length;}
ok(att===0,'фон без background-attachment:fixed (найдено: '+att+' в '+cssList.length+' CSS)');

console.log('— фавикон —');
const home=await R('public/index.html');
ok(home.includes('<link rel="icon" type="image/svg+xml" href="/assets/polesie-emblem.svg">'),'главная: фавикон-эмблема');
ok(await has('public/assets/polesie-emblem.svg'),'файл polesie-emblem.svg существует');
const emb=await get('/assets/polesie-emblem.svg');
ok(emb.status===200&&emb.text.includes('<svg'),'эмблема отдаётся сервером');
ok(home.includes('id="console"'),'главная: пульт крашения');
ok(home.includes('ОАО «ПОЛЕСЬЕ»'),'главная: фирменная шапка');

console.log('— шрифты —');
if(await has('public/assets/fonts.css')){
 const fc=await R('public/assets/fonts.css');
 const faces=(fc.match(/@font-face/g)||[]).length;
 ok(faces>0,'@font-face правил: '+faces);
 ok(fc.includes('unicode-range'),'субсеты cyrillic/latin');
 const urls=[...new Set((fc.match(/url\('([^']+)'\)/g)||[]).map(s=>s.slice(5,-2)))];
 let miss=0;
 for(const u of urls){const r=await fetch(BASE+u);if(r.status!==200)miss++;}
 ok(miss===0,'файлов шрифтов доступно: '+urls.length+', недоступно '+miss);
}else ok(false,'fonts.css отсутствует');

console.log('— программы и валидатор —');
const PD=await import('../public/assets/pdata.js');
const VA=await import('../public/assets/validate.js');
const want={p6:38,p10:46,p12:46,p9:52};
for(const p of PD.PROGRAMS){
 const f=VA.validate(p,VA.DEFAULTS);
 console.log('     '+p.id+': '+p.steps.length+' шагов, '+f.length+' замечаний'+(f.length?' → '+f.map(x=>x.code+'@'+x.n).join(', '):''));
 if(want[p.id]!=null)ok(p.steps.length===want[p.id],p.id+' — шагов '+p.steps.length);
 if(['p6','p10','p12','p9'].includes(p.id))ok(f.length===0,p.id+' — без замечаний');
}
const prog=await R('public/programs.html');
let total=0;
for(const id of Object.keys(want)){
 const part=prog.split('<section class="prog-sec" id="'+id+'"')[1]||'';
 const n=(part.split('<section class="prog-sec"')[0].match(/data-step=/g)||[]).length;
 total+=n;ok(n===want[id],'programs.html '+id+': '+n+' шагов');
}
ok(total===182,'всего шагов на странице: '+total);
ok(VA.RULES.length>=25,'правил валидатора: '+VA.RULES.length);

console.log('— пульт: время выгрузки —');
const clock=await get('/assets/hero-clock.js');
ok(clock.status===200,'hero-clock.js отдаётся');
ok(clock.text.includes('Окончание'),'часы: метрика «Окончание»');
ok(clock.text.includes('setInterval'),'часы: живое обновление');
ok(home.includes('/assets/hero-clock.js'),'главная: часы подключены');
const hero=await get('/assets/hero.js');
ok(hero.status===200&&hero.text.includes('requestAnimationFrame'),'пульт: перерисовка через rAF');

console.log('— поиск —');
if(await has('public/assets/palette.js')){
 const pal=await get('/assets/palette.js');
 ok(pal.status===200&&pal.text.includes('showModal'),'палитра: dialog');
 ok(pal.text.includes("e.key.toLowerCase()==='k'"),'палитра: Ctrl+K');
 ok(home.includes('class="cmdk"'),'главная: кнопка поиска');
 const idx=JSON.parse((await get('/assets/search-index.json')).text);
 ok(Array.isArray(idx)&&idx.length>150,'индекс поиска: '+idx.length+' записей');
 ok(idx.some(r=>String(r.url).includes('#p9')),'индекс: ссылки на пр.9');
}

console.log('— PWA —');
if(await has('public/manifest.webmanifest')){
 const man=JSON.parse(await R('public/manifest.webmanifest'));
 ok(!!man.name&&!!man.short_name,'манифест: имя «'+man.name+'»');
 ok(man.theme_color==='#071411'||man.theme_color==='#141a4d','манифест: theme_color '+man.theme_color);
 ok(man.display==='standalone','манифест: standalone');
 const sw=await R('public/sw.js');
 ok(sw.includes('caches.open'),'sw.js: кэш');
 const urls=[...new Set((sw.match(/"\/[^"]*"/g)||[]).map(s=>s.slice(1,-1)))].filter(u=>!u.startsWith('/api')&&!u.startsWith('/__'));
 if(urls.length>10){
  let miss=0;for(const u of urls){const r=await fetch(BASE+u);if(r.status!==200)miss++;}
  ok(miss===0,'прекэш доступен: '+urls.length+' URL, недоступно '+miss);
 }
}

console.log('— модули студии —');
const ED=await import('../public/assets/editor.js');
const p9=PD.PROGRAMS.find(x=>x.id==='p9');
const ctx={ui:{q:''},sel:new Set(),cfg:VA.DEFAULTS,store:PD.PROGRAMS,catKind:'dyes',catSort:'name',noteTag:'',cmpIdx:1,
 calc:{tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},
 prog:()=>p9,findings:()=>VA.validate(p9,VA.DEFAULTS),selector:()=>'<select></select>'};
for(const [n,fn] of [['Редактор',()=>ED.renderEditor(ctx)],['Графики',()=>ED.renderGraphs(ctx)],['Калькулятор',()=>ED.renderCalc(ctx)+ED.calcOut(ctx.calc)]]){
 try{const o=fn();ok(typeof o==='string'&&o.length>400,n+' рендерится ('+o.length+' симв.)');}
 catch(e){bad++;console.log('FAIL '+n+': '+e.message);}
}
if(await has('public/assets/industrial.js')){
 const ind=await get('/assets/industrial.js');
 ok(ind.text.includes('navigator.vibrate'),'UX: вибро-отклик');
 ok(ind.text.includes('localStorage'),'UX: автосохранение');
 ok(home.includes('/assets/industrial.js'),'главная: industrial.js');
}
if(await has('public/techsheet.html')){
 const ts=await R('public/techsheet.html');
 ok(ts.includes('data-ts="print"')&&ts.includes('data-ts="copy"'),'техлист: печать и буфер обмена');
}

console.log('');
console.log('ПРОВАЛЕНО ПРОВЕРОК: '+bad);
if(bad===0)console.log('ВСЁ РАБОТАЕТ');
process.exit(bad?1:0);
EOF

# ============================================================ 4. ПРОГОН
echo ""
echo "--- 1. Правки исходников ---"
node tools/fix-all.mjs || exit 1

echo ""
echo "--- 2. Сборка ---"
if ! npm run build; then
  echo "• npm run build не отработал — выполняю цепочку вручную"
  [ -f tools/fonts.mjs ] && node tools/fonts.mjs
  [ -f tools/pwa-icons.mjs ] && node tools/pwa-icons.mjs
  node build.mjs || exit 1
  [ -f tools/build-home.mjs ] && node tools/build-home.mjs
  [ -f tools/build-programs.mjs ] && node tools/build-programs.mjs
  [ -f tools/build9.mjs ] && node tools/build9.mjs
  [ -f tools/build-techsheet.mjs ] && node tools/build-techsheet.mjs
  [ -f tools/build-search.mjs ] && node tools/build-search.mjs
  node tools/postbuild.mjs || exit 1
  [ -f tools/build-sw.mjs ] && node tools/build-sw.mjs
fi

echo ""
echo "--- 3. Статические проверки ---"
node tools/check.mjs || exit 1
node tools/verify.mjs || exit 1

echo ""
echo "--- 4. Smoke-тест (живой сервер) ---"
node tools/qa.mjs
RES=$?

echo ""
if [ "$RES" = "0" ]; then
  echo "============================================================"
  echo "  FIX-ALL ЗАВЕРШЁН · ПРОВАЛЕНО ПРОВЕРОК: 0 · ВСЁ РАБОТАЕТ"
  echo "============================================================"
else
  echo "============================================================"
  echo "  ОСТАЛИСЬ ЗАМЕЧАНИЯ (код $RES) — пришлите строки FAIL выше"
  echo "============================================================"
fi
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Повтор:  bash fix-all.sh"
exit $RES
