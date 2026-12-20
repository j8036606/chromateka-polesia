import fs from 'node:fs/promises';
let n=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;let s=await fs.readFile(p,'utf8');
 if(s.includes('/assets/boot.js'))continue;
 s=s.replace('</head>','<script src="/assets/boot.js"></script></head>');
 await fs.writeFile(p,s,'utf8');n++;
}
console.log('boot.js подключён к '+n+' страницам');
