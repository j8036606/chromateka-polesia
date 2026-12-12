import fs from 'node:fs/promises';
import path from 'node:path';
import {execFileSync} from 'node:child_process';
const roots=['api','public/assets','src','tools'];
const files=['build.mjs','dev-server.mjs','server.mjs'];
for(const r of roots){for(const f of await fs.readdir(r)){if(f.endsWith('.js')||f.endsWith('.mjs'))files.push(path.join(r,f));}}
let bad=0;
for(const f of files){try{execFileSync(process.execPath,['--check',f],{stdio:'pipe'});console.log('ok   '+f);}catch(e){bad++;console.log('FAIL '+f+'\n'+e.stderr.toString());}}
const html=await fs.readdir('public');
for(const f of html.filter(x=>x.endsWith('.html'))){
 const s=await fs.readFile('public/'+f,'utf8');
 if(!/<html lang="ru">/.test(s)){bad++;console.log('FAIL lang '+f);}
 if(!/<title>/.test(s)){bad++;console.log('FAIL title '+f);}
 if(/ style="/.test(s)){bad++;console.log('FAIL inline-style (CSP) '+f);}
}
console.log(bad?'\nОшибок: '+bad:'\nПроверки пройдены: '+files.length+' скриптов, '+html.filter(x=>x.endsWith('.html')).length+' страниц');
process.exit(bad?1:0);
