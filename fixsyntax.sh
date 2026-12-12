set -e
cd ~/chromateka-polesia

node - <<'NODEEOF'
import fs from 'node:fs';
let n=0;

const p1='public/assets/opsdata.js';
let a=fs.readFileSync(p1,'utf8');
if(a.includes('return calcBatch{')){
  a=a.replace('return calcBatch{','return calcBatch({');
  fs.writeFileSync(p1,a);n++;
  console.log('✓ opsdata.js: восстановлена открывающая скобка вызова calcBatch({...})');
}else if(a.includes('return calcBatch({')){
  console.log('• opsdata.js: вызов уже корректен');
}else{
  console.log('✗ opsdata.js: шаблон не найден, пришлите строку: grep -n "calcBatch" public/assets/opsdata.js');
  process.exit(1);
}

const p2='public/assets/ops.js';
let b=fs.readFileSync(p2,'utf8');
if(b.includes('paretoSVG(defs)')){
  b=b.replace('paretoSVG(defs)','paretoSVG(pareto(defs))');
  fs.writeFileSync(p2,b);n++;
  console.log('✓ ops.js: диаграмма Парето во вкладке KPI строится из агрегированных причин, а не из сырых записей');
}else{
  console.log('• ops.js: Парето уже корректен');
}
console.log('Применено правок: '+n);
NODEEOF

node tools/check.mjs
node build.mjs
node tools/postbuild.mjs

echo "=== СИНТАКСИС И СБОРКА В ПОРЯДКЕ ==="
echo "Перезапуск: pkill -f dev-server.mjs ; node dev-server.mjs"
echo "Открыть:  http://localhost:8080/studio"
