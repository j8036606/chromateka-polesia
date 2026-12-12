const BASE=process.env.BASE||'http://localhost:8080';
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const home=await(await fetch(BASE+'/')).text();
ok(home.includes('href="/assets/polesia-team.svg" type="image/svg+xml"'),'главная: SVG-фавикон команды');
ok(home.includes('href="/assets/polesia-team-32.png"'),'главная: PNG 32×32');
ok(home.includes('href="/assets/polesia-team-192.png"'),'главная: PNG 192×192');
ok(home.includes('rel="apple-touch-icon" href="/assets/polesia-team-180.png"'),'главная: apple-touch-icon 180');
ok(!home.includes('polesie-emblem.svg'),'главная: прежняя эмблема снята с фавикона');
ok(home.includes('ОАО «ПОЛЕСЬЕ»'),'главная: фирменная шапка сохранена');
ok(home.includes('id="console"'),'главная: пульт крашения сохранён');
ok(!/ style="/.test(home),'главная: без inline-стилей (CSP)');
const svg=await fetch(BASE+'/assets/polesia-team.svg');
const st=await svg.text();
ok(svg.status===200&&st.includes('<svg'),'SVG отдаётся ('+st.length+' байт)');
ok((st.match(/<circle/g)||[]).length>=12,'SVG: три фигуры прорисованы');
ok(st.includes('#F0455C')||st.includes('scarf'),'SVG: красные галстуки');
for(const [f,dim] of [['polesia-team-32.png',32],['polesia-team-180.png',180],['polesia-team-192.png',192]]){
 const r=await fetch(BASE+'/assets/'+f);
 const b=Buffer.from(await r.arrayBuffer());
 const sig=b.subarray(0,8).toString('hex')==='89504e470d0a1a0a';
 const w=b.readUInt32BE(16),h=b.readUInt32BE(20);
 ok(r.status===200&&sig&&w===dim&&h===dim,f+' → '+r.status+' PNG '+w+'×'+h+' · '+Math.round(b.length/1024)+' КБ');
}
for(const p of ['/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin']){
 const r=await fetch(BASE+p);const t=await r.text();
 ok(r.status===200&&!/ style="/.test(t),p+' '+r.status+' без inline-стилей');
 ok(!t.includes('polesia-team'),p+' — фавикон не тронут');
 ok(t.includes('/assets/icon.svg'),p+' — прежняя иконка сохранена');
 ok(t.includes('class="cmdk"'),p+' — поиск доступен');
}
const man=await(await fetch(BASE+'/manifest.webmanifest')).text();
ok(man.includes('/assets/icon.svg'),'PWA-иконка сайта не изменена');
console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nФАВИКОН КОМАНДЫ УСТАНОВЛЕН: SVG + PNG 32/180/192, только на главной');
process.exit(bad?1:0);
