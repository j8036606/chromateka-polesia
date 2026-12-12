set -e
cd ~/chromateka-polesia

cat > public/assets/polesie-emblem.svg <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64" role="img" aria-label="ОАО Полесье — эмблема">
<defs>
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#141c46"/><stop offset="1" stop-color="#080c22"/></linearGradient>
<linearGradient id="star" x1="0.1" y1="0" x2="0.9" y2="1"><stop offset="0" stop-color="#FF3B54"/><stop offset="0.55" stop-color="#E01F38"/><stop offset="1" stop-color="#A8112A"/></linearGradient>
<linearGradient id="fire" x1="0.5" y1="0" x2="0.5" y2="1"><stop offset="0" stop-color="#FFD86B"/><stop offset="0.5" stop-color="#FF8A2B"/><stop offset="1" stop-color="#FF3B54"/></linearGradient>
<linearGradient id="bust" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#FFE7C2"/></linearGradient>
</defs>
<rect width="64" height="64" rx="14" fill="url(#bg)"/>
<rect x="1.2" y="1.2" width="61.6" height="61.6" rx="13" fill="none" stroke="#FF3B54" stroke-opacity="0.45" stroke-width="1.6"/>
<path d="M32 3.2c2.4 5.2 6.6 6.6 5.6 11.4-.5 2.6-3 4.2-5.6 4.2s-5.1-1.6-5.6-4.2c-1-4.8 3.2-6.2 5.6-11.4z" fill="url(#fire)"/>
<path d="M32 7.6c1.3 2.9 3.4 3.8 2.9 6.3-.3 1.5-1.6 2.4-2.9 2.4s-2.6-.9-2.9-2.4c-.5-2.5 1.6-3.4 2.9-6.3z" fill="#FFE9A8" opacity=".92"/>
<path d="M32 16 L37.17 30.88 L52.93 31.20 L40.37 40.72 L44.93 55.80 L32 46.80 L19.07 55.80 L23.63 40.72 L11.07 31.20 L26.83 30.88 Z" fill="url(#star)" stroke="#FFC24B" stroke-width="1.1" stroke-linejoin="round"/>
<path d="M33.4 25.6c-4.2 0-7 3.1-7 6.7 0 1.6.5 2.9 1.4 3.9l-2.2 1.5 2.6 1.1v2.5c-3.9 1.1-6.6 3.7-7.3 6.9h22.2c-.7-3.2-3.4-5.8-7.3-6.9v-8.1c0-4.2-1-8.5-2.4-8.5z" fill="url(#bust)"/>
<circle cx="26.6" cy="32.4" r="1.15" fill="#0d1233"/>
</svg>
EOF

cat >> public/assets/app.css <<'EOF'
/* Фирменный блок шапки: ОАО «Полесье» — насыщенный красно-золотой градиент */
:root{--font-brand:'Chroma Text','Chroma Display',system-ui,"Segoe UI",Roboto,sans-serif;
 --brand-fire:#FF3B54;--brand-ember:#FF7A34;--brand-gold:#FFC24B}
.brand{display:flex;align-items:center;gap:11px;flex:0 0 auto;min-width:0;color:var(--brand-gold)}
.brand svg,.brand .mark{width:30px;height:30px;flex:0 0 auto;color:var(--brand-fire);
 filter:drop-shadow(0 2px 10px rgba(255,59,84,.42))}
.brand-tx{display:flex;flex-direction:column;justify-content:center;min-width:0;line-height:1.02}
.brand-tx b{font-family:var(--font-brand);font-weight:800;font-size:19px;letter-spacing:.055em;
 text-transform:uppercase;color:var(--brand-fire);white-space:nowrap;
 text-shadow:0 1px 14px rgba(255,59,84,.30)}
@supports ((-webkit-background-clip:text) or (background-clip:text)){
 .brand-tx b{background-image:linear-gradient(96deg,var(--brand-fire) 0%,var(--brand-ember) 44%,var(--brand-gold) 100%);
  -webkit-background-clip:text;background-clip:text;-webkit-text-fill-color:transparent;color:transparent;
  text-shadow:none;filter:drop-shadow(0 1px 9px rgba(255,59,84,.38))}
}
.brand-tx i{font-style:normal;font-family:var(--font-mono);font-weight:600;font-size:9.5px;
 letter-spacing:.17em;text-transform:uppercase;color:var(--brand-gold);margin-top:4px;white-space:nowrap;
 opacity:.94}
.brand-tx i::before{content:"";display:inline-block;width:14px;height:2px;margin-right:7px;vertical-align:3px;
 background:linear-gradient(90deg,var(--brand-fire),var(--brand-gold));border-radius:2px}
header{border-bottom-color:#3a2a52}
header::after{content:"";position:absolute;left:0;right:0;bottom:-1px;height:1px;
 background:linear-gradient(90deg,transparent,rgba(255,59,84,.55) 18%,rgba(255,194,75,.55) 52%,transparent)}
header{position:sticky}
@media(max-width:860px){
 .brand{gap:9px}
 .brand svg,.brand .mark{width:26px;height:26px}
 .brand-tx b{font-size:16.5px;letter-spacing:.045em}
 .brand-tx i{font-size:8.4px;letter-spacing:.13em;margin-top:3px}
 .brand-tx i::before{width:10px;margin-right:5px}
}
@media(max-width:400px){
 .brand-tx b{font-size:15px}
 .brand-tx i{font-size:7.8px;letter-spacing:.1em}
}
@media print{.brand-tx b{color:#000;-webkit-text-fill-color:#000;background:none;filter:none}.brand-tx i{color:#000}}
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const NEW='<span class="brand"><span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span>';
const NEWLOGO='<span class="brand">'+ "'+LOGO+'" +'<span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span>';
const targets=[
 ['build.mjs', [['+LOGO+\'<b>ХРОМАТЕКА</b></span>', '+LOGO+\'<span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span>']]],
 ['tools/build-home.mjs', [['<span class="brand"><b>ХРОМАТЕКА</b></span>', NEW]]],
 ['tools/build-programs.mjs', [['<span class="brand"><b>ХРОМАТЕКА</b></span>', NEW]]],
 ['tools/build9.mjs', [['<span class="brand"><b>ХРОМАТЕКА</b></span>', NEW]]],
 ['public/studio.html', [['<span class="brand"><b>ХРОМАТЕКА · СТУДИЯ</b></span>',
   '<span class="brand"><span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня · Студия</i></span></span>']]]
];
let changed=0;
for(const [file,reps] of targets){
 let s=fs.readFileSync(file,'utf8'),hit=0;
 for(const [a,b] of reps){ if(s.includes(a)){s=s.split(a).join(b);hit++;} }
 if(hit){fs.writeFileSync(file,s);changed++;console.log('OK   '+file+' — фирменный блок обновлён');}
 else if(s.includes('ОАО «ПОЛЕСЬЕ»')) console.log('• '+file+' — уже обновлён');
 else {console.log('FAIL '+file+' — шаблон шапки не найден');process.exit(1);}
}
const hf='tools/build-home.mjs';
let h=fs.readFileSync(hf,'utf8');
const oldIcons='<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg">';
const newIcons='<link rel="icon" href="/assets/polesie-emblem.svg" type="image/svg+xml" sizes="any"><link rel="apple-touch-icon" href="/assets/polesie-emblem.svg"><link rel="alternate icon" href="/assets/icon.svg"><meta name="application-name" content="ОАО «Полесье»">';
if(h.includes(oldIcons)){h=h.replace(oldIcons,newIcons);fs.writeFileSync(hf,h);console.log('OK   главная: фавикон-эмблема Полесья (только index)');}
else if(h.includes('polesie-emblem.svg')) console.log('• главная: эмблема уже подключена');
else {console.log('FAIL главная: блок иконок не найден');process.exit(1);}
console.log('Файлов обновлено: '+changed);
NODEEOF

node tools/check.mjs
node build.mjs
node tools/build-home.mjs
node tools/build-programs.mjs
node tools/build9.mjs
node tools/postbuild.mjs
node tools/verify.mjs

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
sleep 2

node - <<'NODEEOF'
const base='http://localhost:8080';let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const home=await(await fetch(base+'/')).text();
ok(home.includes('<b>ОАО «ПОЛЕСЬЕ»</b>'),'главная: название в шапке');
ok(home.includes('<i>Будущее создаём сегодня</i>'),'главная: слоган в шапке');
ok(!home.includes('<b>ХРОМАТЕКА</b>'),'главная: старое название убрано');
ok(home.includes('href="/assets/polesie-emblem.svg" type="image/svg+xml"'),'главная: фавикон-эмблема');
ok(home.includes('rel="apple-touch-icon" href="/assets/polesie-emblem.svg"'),'главная: apple-touch-icon эмблема');
const emb=await fetch(base+'/assets/polesie-emblem.svg');
const embTxt=await emb.text();
ok(emb.status===200&&embTxt.includes('<svg'),'эмблема отдаётся ('+embTxt.length+' байт)');
ok(embTxt.includes('url(#star)')&&embTxt.includes('url(#fire)'),'эмблема: звезда и пламя');
const pages=['/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin'];
for(const p of pages){
 const r=await fetch(base+p);const t=await r.text();
 ok(r.status===200,p+' '+r.status);
 ok(t.includes('ОАО «ПОЛЕСЬЕ»'),p+' — новая шапка');
 ok(!/ style="/.test(t),p+' — без inline-стилей');
 if(p!=='/studio'&&p!=='/admin') ok(!t.includes('polesie-emblem.svg'),p+' — фавикон не тронут');
 ok(t.includes('/assets/icon.svg'),p+' — прежняя иконка сохранена');
}
const css=await(await fetch(base+'/assets/app.css')).text();
ok(css.includes('--brand-fire:#FF3B54'),'палитра бренда: алый');
ok(css.includes('--brand-gold:#FFC24B'),'палитра бренда: золото');
ok(css.includes('background-clip:text'),'градиентный текст шапки');
ok(css.includes('@supports ((-webkit-background-clip:text) or (background-clip:text))'),'безопасный запасной цвет текста');
ok(css.includes('.brand-tx i::before'),'акцентная линия слогана');
const man=await(await fetch(base+'/manifest.webmanifest')).text();
ok(man.includes('/assets/icon.svg'),'PWA-иконка сайта не изменена');
console.log(bad?'\nОШИБОК: '+bad:'\nГОТОВО: шапка «ОАО ПОЛЕСЬЕ · Будущее создаём сегодня», эмблема только на главной');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ОБНОВЛЕНО: фирменная шапка и фавикон-эмблема на главной ==="
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Кэш браузера: ⓘ → Настройки сайта → Удалить данные"
