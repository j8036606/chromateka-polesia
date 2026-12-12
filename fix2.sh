set -e
cd ~/chromateka-polesia

node - <<'NODEEOF'
import fs from 'node:fs';
const f = 'dev-server.mjs';
const lines = fs.readFileSync(f, 'utf8').split('\n');
const i = lines.findIndex(l => l.startsWith('const ERUDA'));
if (i < 0) { console.log('Строка ERUDA не найдена'); process.exit(1); }
lines[i] = `const ERUDA = '<script src="https://cdn.jsdelivr.net/npm/eruda"></script><script>eruda.init();</script><style>#agent{bottom:92px!important}.eruda-entry-btn{left:12px!important;right:auto!important;top:auto!important;bottom:16px!important}</style>';`;
fs.writeFileSync(f, lines.join('\n'));
console.log('✓ строка ERUDA переписана без конфликта кавычек');
NODEEOF

node --check dev-server.mjs && echo "✓ dev-server.mjs: синтаксис OK"
node --check build.mjs && echo "✓ build.mjs: синтаксис OK"
node build.mjs
echo "=== ГОТОВО ==="
