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
