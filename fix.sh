set -e
cd ~/chromateka-polesia

node - <<'NODEEOF'
import fs from 'node:fs';
let s = fs.readFileSync('dev-server.mjs','utf8');
const old = "eruda.init();</script>";
const neu = "eruda.init();var b=document.querySelector('.eruda-entry-btn');if(b){b.style.left='12px';b.style.right='auto';b.style.top='auto';b.style.bottom='96px';}</script>";
if(s.includes(old)){ s = s.replace(old, neu); fs.writeFileSync('dev-server.mjs', s); console.log('✓ Eruda перенесена влево, кнопка агента освобождена'); }
else console.log('• Eruda уже перенесена');
NODEEOF

cat >> public/assets/app.css <<'EOF'
@media(max-width:860px){
header::after{content:"";position:absolute;right:0;bottom:0;width:48px;height:46px;background:linear-gradient(90deg,transparent,#10163f 70%);pointer-events:none}
nav{padding-right:34px}
}
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
let s = fs.readFileSync('build.mjs','utf8');
const start = s.indexOf("const LOGO=");
const end = s.indexOf("\n", start);
const logo = "const LOGO='<svg viewBox=\"0 0 64 64\" aria-hidden=\"true\"><circle cx=\"32\" cy=\"32\" r=\"29\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"3\"/><path d=\"M23 46 L41 46 L37 20 L27 20 Z\" fill=\"currentColor\"/><path d=\"M25.6 26 h12.8 M24.9 32 h14.2 M24.2 38 h15.6 M23.5 44 h17\" stroke=\"#10163f\" stroke-width=\"1.7\"/><path d=\"M37 20 C45 18 49 25 46 31\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.6\" stroke-linecap=\"round\"/></svg>';";
s = s.slice(0,start) + logo + s.slice(end);
fs.writeFileSync('build.mjs', s);
console.log('✓ Логотип: бобина с намоткой и свободной нитью');
NODEEOF

node build.mjs
echo "=== ПРАВКИ ПРИМЕНЕНЫ ==="
