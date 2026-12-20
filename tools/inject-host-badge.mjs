import fs from 'node:fs/promises';
let n=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;let s=await fs.readFile(p,'utf8');
 if(s.includes('/assets/host-badge.js'))continue;
 s=s.replace('</body>','<script src="/assets/host-badge.js"></script></body>');
 await fs.writeFile(p,s,'utf8');n++;
}
console.log('host-badge.js подключён к '+n+' новым страницам');
