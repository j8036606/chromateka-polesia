import fs from 'node:fs/promises';
const Y=String(new Date().getFullYear());
const STATUS='ОАО «Полесье» · Цех крашения · PWA Offline Ready · <span data-year>'+Y+'</span>';
let pages=0,filled=0,cls=0,added=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;
 let s=await fs.readFile(p,'utf8');
 const before=s;
 s=s.replace(/<footer\b[\s\S]*?<\/footer>/gi,foot=>{
  let t=foot;
  t=t.replace(/<span([^>]*\bdata-year\b[^>]*)>[^<]*<\/span>/g,(m,a)=>{filled++;return '<span'+a+'>'+Y+'</span>';});
  t=t.replace(/<p\b([^>]*)>([\s\S]*?)<\/p>/g,(m,attrs,body)=>{
   if(/PWA|Цех крашения|Offline/i.test(body)&&!/foot-status/.test(attrs)){
    cls++;
    if(/class="/.test(attrs))return m.replace(/class="/,'class="foot-status ');
    return '<p class="foot-status"'+attrs+'>'+body+'</p>';
   }
   return m;
  });
  if(!/foot-status/.test(t)){t=t.replace(/<\/footer>/i,'<p class="foot-status">'+STATUS+'</p></footer>');added++;}
  if(t.indexOf('©')>-1&&!/data-year/.test(t))t=t.replace(/©(\s*)(?![<\d])/,'©$1<span data-year>'+Y+'</span>');
  if(!/©/.test(t))t=t.replace(/<\/footer>/i,'<p class="foot-copy">© <span data-year>'+Y+'</span> ОАО «Полесье» · Хроматека Полесья</p></footer>');
  return t;
 });
 if(s!==before){await fs.writeFile(p,s,'utf8');pages++;}
}
console.log('fix-footer: страниц '+pages+' · годов предрендерено '+filled+' · классов foot-status '+cls+' · строк добавлено '+added);
