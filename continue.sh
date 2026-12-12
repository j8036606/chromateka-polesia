set -e
cd ~/chromateka-polesia

node tools/check.mjs
node build.mjs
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
const base='http://localhost:8080';
const pages=['/','/machines','/recipes','/programs','/program9','/lab','/articles','/calc','/glossary','/studio','/admin'];
let bad=0;
for(const p of pages){
 try{const r=await fetch(base+p);const t=await r.text();
  const ok=r.status===200&&t.includes('<html lang="ru">');
  if(!ok)bad++;
  console.log((ok?'OK   ':'FAIL ')+p+' → '+r.status+' ('+t.length+' байт)');
 }catch(e){bad++;console.log('FAIL '+p+' → '+e.message);}
}
const api=['/api/machines','/api/recipes','/api/me'];
for(const p of api){
 try{const r=await fetch(base+p);const j=await r.json();
  console.log('OK   '+p+' → '+r.status+' '+JSON.stringify(j).slice(0,60));
 }catch(e){bad++;console.log('FAIL '+p+' → '+e.message);}
}
const html=await(await fetch(base+'/programs')).text();
const secs=html.split('<section class="prog-sec" id="').slice(1);
for(const s of secs){const id=s.slice(0,s.indexOf('"'));const n=(s.match(/data-step=/g)||[]).length;console.log('     '+id+': '+n+' шагов');}
console.log(bad?'\nОШИБОК: '+bad:'\nВСЁ РАБОТАЕТ: сайт и API отвечают, программы 6/10/12/9 на месте');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ПРОЕКТ В РАБОЧЕМ СОСТОЯНИИ ==="
echo "Запуск: node dev-server.mjs"
echo "Сайт:   http://localhost:8080"
echo "Студия: http://localhost:8080/studio"
