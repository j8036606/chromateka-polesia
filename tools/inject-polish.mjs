import fs from 'node:fs/promises';
const has=async p=>{try{await fs.access(p);return true;}catch{return false;}};
const css=await has('public/assets/studio-polish.css');
const js=await has('public/assets/studio-polish.js');
const badge=await has('public/assets/host-badge.js');
let n=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;let s=await fs.readFile(p,'utf8');const before=s;
 const studio=/studio|admin/.test(f);
 if(css&&studio&&!s.includes('/assets/studio-polish.css'))
  s=s.replace('</head>','<link rel="stylesheet" href="/assets/studio-polish.css"></head>');
 if(js&&studio&&!s.includes('/assets/studio-polish.js'))
  s=s.replace('</body>','<script src="/assets/studio-polish.js"></script></body>');
 if(badge&&!s.includes('/assets/host-badge.js'))
  s=s.replace('</body>','<script src="/assets/host-badge.js"></script></body>');
 if(s!==before){await fs.writeFile(p,s,'utf8');n++;}
}
console.log('полировка подключена: '+n+' страниц изменено');
