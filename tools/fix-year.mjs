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
