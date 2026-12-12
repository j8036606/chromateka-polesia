set -e
cd ~/chromateka-polesia

node - <<'NODEEOF'
import fs from 'node:fs';

// 1) dev-server: ERUDA без style-хака (он бесполезен из-за Shadow DOM)
let d = fs.readFileSync('dev-server.mjs','utf8').split('\n');
const i = d.findIndex(l => l.startsWith('const ERUDA'));
d[i] = `const ERUDA = '<script src="https://cdn.jsdelivr.net/npm/eruda"></script><script>eruda.init();</script>';`;
fs.writeFileSync('dev-server.mjs', d.join('\n'));
console.log('✓ ERUDA упрощена');

// 2) app.css: кнопка агента — в ЛЕВЫЙ нижний угол
let c = fs.readFileSync('public/assets/app.css','utf8');
const needle = '#agent{position:fixed;right:14px;bottom:14px;';
if (c.includes(needle)) {
  c = c.replace(needle, '#agent{position:fixed;left:14px;right:auto;bottom:14px;');
  fs.writeFileSync('public/assets/app.css', c);
  console.log('✓ агент перенесён влево');
} else {
  const m = c.match(/#agent\{[^}]*\}/);
  console.log('Текущее правило #agent:', m ? m[0] : 'НЕ НАЙДЕНО');
}
NODEEOF

node --check dev-server.mjs && echo "✓ dev-server.mjs OK"
grep -n "#agent{position" public/assets/app.css
echo "=== ГОТОВО ==="
