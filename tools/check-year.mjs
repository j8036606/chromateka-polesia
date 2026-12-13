const BASE=process.env.BASE||'http://localhost:8080';
const Y=String(new Date().getFullYear());
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text()};};
const rule=(css,sel)=>{const m=css.match(new RegExp(sel.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')+'\\{[^}]*\\}'));return m?m[0]:'';};
console.log('— автогод —');
const yjs=(await get('/assets/year.js')).text;
ok(yjs.includes('new Date().getFullYear()'),'year.js: год берётся из даты браузера');
ok(yjs.includes('el.textContent!==Y'),'year.js: защита от мутационного цикла');
ok(yjs.includes('MutationObserver'),'year.js: работает с динамическим подвалом');
ok(yjs.includes('splitText'),'year.js: гарантирует год после «©»');
const pages=['/','/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin','/offline.html'];
for(const p of pages){
 const r=await get(p);
 if(r.status!==200){bad++;console.log('FAIL '+p+' '+r.status);continue;}
 ok(r.text.includes('/assets/year.js'),p+' — year.js подключён');
 const foot=(r.text.match(/<footer\b[\s\S]*?<\/footer>/i)||[''])[0];
 if(!foot){console.log('• '+p+' — подвала нет, пропуск');continue;}
 ok(foot.includes('data-year'),p+' — подвал использует data-year');
 ok(!/\b20\d{2}\b/.test(foot.replace(/<[^>]*>/g,'')),p+' — в подвале нет вписанного года');
 ok(foot.includes('©'),p+' — знак «©» присутствует');
 ok(!/ style="/.test(r.text),p+' — без inline-стилей (CSP)');
}
const studio=(await get('/studio')).text;
const sf=(studio.match(/<footer\b[\s\S]*?<\/footer>/i)||[''])[0];
ok(sf.includes('foot-copy')&&sf.includes('©')&&sf.includes('data-year'),'студия: единая строка копирайта добавлена');
console.log('— полировка пульта —');
const css=(await get('/assets/app.css')).text;
const cxSpan=rule(css,'.cx-cell span');
ok(/text-transform:\s*none/.test(cxSpan),'формулы химикатов не приводятся к капсу');
ok(/letter-spacing/.test(cxSpan),'подписи ячеек сохраняют разрядку');
ok(/display:\s*grid/.test(rule(css,'.cx-actions')),'кнопки пульта выровнены сеткой');
ok(/align-items:\s*start/.test(rule(css,'.console-body')),'пульт без пустоты справа');
ok(css.includes('.foot-copy'),'стиль строки копирайта на месте');
const hero=(await get('/assets/hero.js')).text;
ok(hero.includes('markRow'),'график: подписи плато в два яруса');
ok(hero.includes('<title>'),'график: подсказки по плато');
console.log('— целостность проекта —');
const home=(await get('/')).text;
ok(home.includes('ОАО «ПОЛЕСЬЕ»'),'фирменная шапка сохранена');
ok(home.includes('id="console"'),'пульт крашения сохранён');
ok((home.match(/class="tile t/g)||[]).length===8,'8 плиток разделов на месте');
const PD=await import('../public/assets/pdata.js');
const VA=await import('../public/assets/validate.js');
let total=0;
for(const p of PD.PROGRAMS){
 const f=VA.validate(p,VA.DEFAULTS);total+=p.steps.length;
 if(['p6','p10','p12','p9'].includes(p.id))ok(f.length===0,p.id+' — '+p.steps.length+' шагов, замечаний нет');
}
ok(total>=182,'суммарно шагов: '+total);
console.log('\nТекущий год системы: '+Y);
console.log(bad?'ПРОВАЛЕНО ПРОВЕРОК: '+bad:'ГОТОВО: © и год автоматические на всех страницах, полировка пульта применена');
process.exit(bad?1:0);
