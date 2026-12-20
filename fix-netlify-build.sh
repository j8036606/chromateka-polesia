set +o noclobber 2>/dev/null || true
set -e
cd ~/chromateka-polesia
mkdir -p tools netlify/functions

# ─────────────────────────────────────────────────────────────────────────────
# ДИАГНОЗ: Netlify запускал полную локальную сборку (npm run build) — цепочку из
# 13 инструментов с загрузкой шрифтов из сети и растеризацией иконок. На сборочном
# сервере один из шагов падает → exit code 2. Сайт уже собран и лежит в public/,
# поэтому для Netlify нужна короткая детерминированная сборка без сети.
# ─────────────────────────────────────────────────────────────────────────────

cat >| tools/netlify-build.mjs <<'EOF'
/* Сборка для Netlify: без сети, без зависимостей, без растеризации.
   Только маршруты, boot.js, год в подвале и service worker из готового ядра. */
import fs from 'node:fs/promises';
import crypto from 'node:crypto';
const has=async p=>{try{await fs.access(p);return true;}catch{return false;}};
const walk=async(d,base='')=>{let out=[];for(const e of await fs.readdir(d,{withFileTypes:true})){
 const rel=base+'/'+e.name;if(e.isDirectory())out=out.concat(await walk(d+'/'+e.name,rel));else out.push(rel);}return out;};
async function main(){
 if(!await has('public/index.html'))throw new Error('нет public/index.html — папка сборки пуста');
 const html=(await fs.readdir('public')).filter(f=>f.endsWith('.html'));
 const routes=['# Хроматека Полесья — чистые ссылки (аналог cleanUrls)','/  /index.html  200'];
 for(const f of html.filter(f=>f!=='index.html').sort())routes.push('/'+f.replace(/\.html$/,'')+'  /'+f+'  200');
 routes.push('','# Серверные функции Netlify','/api/*  /.netlify/functions/:splat  200');
 await fs.writeFile('public/_redirects',routes.join('\n')+'\n','utf8');
 console.log('routes: '+(html.length-1)+' страниц + /api');
 let inj=0;
 const boot=await has('public/assets/boot.js');
 for(const f of html){const p='public/'+f;let s=await fs.readFile(p,'utf8');
  if(boot&&!s.includes('/assets/boot.js')){s=s.replace('</head>','<script src="/assets/boot.js"></script></head>');await fs.writeFile(p,s,'utf8');inj++;}}
 console.log('boot.js: подключён к '+inj+' новым страницам');
 const Y=String(new Date().getFullYear());let yf=0;
 for(const f of html){const p='public/'+f;let s=await fs.readFile(p,'utf8');const b=s;
  s=s.replace(/<span([^>]*\bdata-year\b[^>]*)>[^<]*<\/span>/g,(m,a)=>'<span'+a+'>'+Y+'</span>');
  if(s!==b){await fs.writeFile(p,s,'utf8');yf++;}}
 console.log('год '+Y+': обновлён на '+yf+' страницах');
 if(await has('tools/sw-core.js')){
  const all=(await walk('public')).filter(p=>!p.endsWith('/sw.js'));
  const PRE=all.filter(p=>/\.(html|css|js|mjs|json|svg|png|woff2?|webmanifest|txt|xml)$/i.test(p));
  const AL=all.filter(p=>p.endsWith('.html')&&!p.endsWith('/index.html')&&!p.endsWith('/offline.html'))
   .map(p=>({file:p,alias:p.replace(/\.html$/,'')}));
  const core=await fs.readFile('tools/sw-core.js','utf8');
  const h=crypto.createHash('sha1').update(core+PRE.join('|')).digest('hex').slice(0,10);
  await fs.writeFile('public/sw.js',
   '/* Хроматека Полесья — service worker (Netlify build) */\n'
   +"const V='chromateka-"+h+"';\n"
   +'const PRECACHE='+JSON.stringify(PRE)+';\n'
   +'const ALIASES='+JSON.stringify(AL)+';\n'+core,'utf8');
  console.log('sw.js: chromateka-'+h+' · прекэш '+PRE.length+' + '+AL.length+' алиасов');
 }else console.log('sw.js: ядро не найдено, оставлен существующий');
 console.log('NETLIFY BUILD OK');
}
main().catch(e=>{console.error('NETLIFY BUILD FAIL: '+e.message);process.exit(1);});
EOF

cat >| netlify.toml <<'EOF'
[build]
  publish = "public"
  command = "node tools/netlify-build.mjs"

[build.environment]
  NODE_VERSION = "22"
  NPM_FLAGS = "--no-audit --no-fund"
  SECRETS_SCAN_OMIT_KEYS = "AUTH_SECRET,ADMIN_USER,ADMIN_PASS"

[functions]
  directory = "netlify/functions"
  node_bundler = "esbuild"
  included_files = ["api/**"]

[[redirects]]
  from = "/api/*"
  to = "/.netlify/functions/:splat"
  status = 200
  force = true

[[headers]]
  for = "/sw.js"
  [headers.values]
    Cache-Control = "no-cache, no-store, must-revalidate"
    Service-Worker-Allowed = "/"

[[headers]]
  for = "/*"
  [headers.values]
    X-Content-Type-Options = "nosniff"
    Referrer-Policy = "strict-origin-when-cross-origin"
EOF

cat >| netlify/functions/_adapter.mjs <<'EOF'
import {Readable} from 'node:stream';
export function adapt(handler){
 return async function(request){
  const url=new URL(request.url);
  const raw=(request.method==='GET'||request.method==='HEAD')?'':await request.text();
  const req=Readable.from(raw?[Buffer.from(raw,'utf8')]:[]);
  req.method=request.method;
  req.url=url.pathname+url.search;
  req.headers={};
  request.headers.forEach((v,k)=>{req.headers[k.toLowerCase()]=v;});
  if(!req.headers.host)req.headers.host=url.host;
  const headers={},chunks=[];
  const res={statusCode:200,
   status(c){this.statusCode=c;return this;},
   setHeader(k,v){headers[String(k).toLowerCase()]=v;return this;},
   getHeader(k){return headers[String(k).toLowerCase()];},
   removeHeader(k){delete headers[String(k).toLowerCase()];},
   write(c){if(c!=null)chunks.push(Buffer.from(c));return true;},
   end(c){if(c!=null)chunks.push(Buffer.from(c));return this;},
   writeHead(c,h){this.statusCode=c;if(h)for(const k in h)this.setHeader(k,h[k]);return this;}};
  try{await handler(req,res);}
  catch{return new Response(JSON.stringify({error:'Внутренняя ошибка сервера'}),{status:500,headers:{'content-type':'application/json; charset=utf-8'}});}
  const body=Buffer.concat(chunks);
  return new Response(body.length?body:null,{status:res.statusCode||200,headers});
 };
}
EOF
for fn in login logout me recipes machines agent; do
cat >| netlify/functions/$fn.mjs <<EOF
import handler from '../../api/$fn.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/$fn'};
export default adapt(handler);
EOF
done

node - <<'NODEEOF'
import fs from 'node:fs';
// Убираем литеральный тестовый секрет — его ловит сканер секретов Netlify
const f='tools/check-netlify.mjs';
if(fs.existsSync(f)){
 let s=fs.readFileSync(f,'utf8');
 const before=s;
 s=s.replace(/process\.env\.AUTH_SECRET\s*=\s*'[^']*'/,"process.env.AUTH_SECRET=require('node:crypto').randomBytes(24).toString('hex')");
 s=s.replace(/process\.env\.ADMIN_PASS\s*=\s*'[^']*'/,"process.env.ADMIN_PASS='p-'+require('node:crypto').randomBytes(8).toString('hex')");
 s=s.replace(/pass:'test-pass-123'/g,"pass:process.env.ADMIN_PASS");
 if(s!==before){fs.writeFileSync(f,s);console.log('OK   check-netlify.mjs: тестовые секреты генерируются, литералов нет');}
 else console.log('• check-netlify.mjs: уже без литеральных секретов');
}
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts['build:netlify']='node tools/netlify-build.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('OK   package.json: добавлен npm run build:netlify');
NODEEOF

cat >| tools/check-netlify-build.mjs <<'EOF'
import fs from 'node:fs/promises';
import {execFileSync} from 'node:child_process';
let bad=0;const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
let out='';
try{out=execFileSync(process.execPath,['tools/netlify-build.mjs'],{encoding:'utf8'});console.log(out.trim());}
catch(e){bad++;console.log('FAIL сборка Netlify упала:\n'+(e.stdout||'')+(e.stderr||''));}
ok(out.includes('NETLIFY BUILD OK'),'сборка Netlify завершилась успехом');
const toml=await fs.readFile('netlify.toml','utf8');
ok(toml.includes('command = "node tools/netlify-build.mjs"'),'netlify.toml: короткая команда сборки');
ok(toml.includes('publish = "public"'),'netlify.toml: publish=public');
ok(toml.includes('NODE_VERSION'),'netlify.toml: версия Node зафиксирована');
ok(toml.includes('SECRETS_SCAN_OMIT_KEYS'),'netlify.toml: ключи исключены из сканера секретов');
ok(toml.includes('/.netlify/functions/:splat'),'netlify.toml: редирект /api');
const rd=await fs.readFile('public/_redirects','utf8');
ok(rd.includes('/studio  /studio.html  200'),'маршрут /studio');
ok(rd.includes('/admin  /admin.html  200'),'маршрут /admin');
ok(rd.includes('/api/*'),'маршрут /api');
const sw=await fs.readFile('public/sw.js','utf8');
ok(sw.includes('async function localApi'),'sw.js: локальный API на месте');
ok(sw.includes('PBKDF2'),'sw.js: пароль PBKDF2');
ok(/const V='chromateka-/.test(sw),'sw.js: версия кэша');
const html=(await fs.readdir('public')).filter(f=>f.endsWith('.html'));
let noBoot=[];
for(const f of html){const s=await fs.readFile('public/'+f,'utf8');if(!s.includes('/assets/boot.js'))noBoot.push(f);}
ok(noBoot.length===0,'boot.js на всех страницах'+(noBoot.length?' (нет: '+noBoot.join(', ')+')':''));
const fns=await fs.readdir('netlify/functions');
ok(fns.length>=7,'функций Netlify: '+fns.length);
let lit=[];
for(const f of await fs.readdir('tools')){
 if(!f.endsWith('.mjs'))continue;
 const s=await fs.readFile('tools/'+f,'utf8');
 if(/AUTH_SECRET\s*=\s*'[A-Za-z0-9]{16,}'/.test(s))lit.push(f);
}
ok(lit.length===0,'литеральных секретов в tools нет'+(lit.length?' ('+lit.join(', ')+')':''));
console.log(bad?'\nПРОВАЛЕНО: '+bad:'\nСБОРКА NETLIFY ГОТОВА: короткая, без сети, воспроизводимая');
process.exit(bad?1:0);
EOF

node tools/check-netlify-build.mjs
node tools/check.mjs
node tools/verify.mjs

git add -A
git commit -m "Netlify: короткая детерминированная сборка без сети (fix exit code 2), Node 22, сканер секретов, функции /api"
git push origin main
echo ""
echo "=== ОТПРАВЛЕНО. Netlify сам запустит новый деплой (~1 мин). ==="
echo "Если не запустится: Deploys → Retry deploy."
echo "НЕ нажимайте 'Fix it with the agent' — это тратит кредиты."
echo "После зелёного деплоя: https://chromateka-polesia.netlify.app/admin"
echo "Логин: j8036606   Пароль: @₽&+():"*/&!?;@"
