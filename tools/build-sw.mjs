import fs from 'node:fs/promises';
import crypto from 'node:crypto';
const walk=async(d,base='')=>{let out=[];for(const e of await fs.readdir(d,{withFileTypes:true})){
 const rel=base+'/'+e.name;if(e.isDirectory())out=out.concat(await walk(d+'/'+e.name,rel));else out.push(rel);}return out;};
const all=(await walk('public')).filter(p=>!p.endsWith('/sw.js'));
const PRECACHE=all.filter(p=>/\.(html|css|js|mjs|json|svg|png|woff2?|webmanifest|txt|xml)$/i.test(p));
const ALIASES=all.filter(p=>p.endsWith('.html')&&!p.endsWith('/index.html')&&!p.endsWith('/offline.html'))
 .map(p=>({file:p,alias:p.replace(/\.html$/,'')}));
const core=await fs.readFile('tools/sw-core.js','utf8');
const hash=crypto.createHash('sha1').update(core+PRECACHE.join('|')).digest('hex').slice(0,10);
const head='/* Хроматека Полесья — service worker (сгенерировано tools/build-sw.mjs) */\n'
 +'const V=\'chromateka-'+hash+'\';\n'
 +'const PRECACHE='+JSON.stringify(PRECACHE)+';\n'
 +'const ALIASES='+JSON.stringify(ALIASES)+';\n';
await fs.writeFile('public/sw.js',head+core,'utf8');
console.log('sw.js: chromateka-'+hash+' · прекэш '+PRECACHE.length+' ресурсов + '+ALIASES.length+' clean-URL алиасов · локальный API включён');
