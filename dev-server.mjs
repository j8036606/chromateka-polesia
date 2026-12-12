import http from 'node:http';
import fs from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath, pathToFileURL} from 'node:url';

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const PUB = path.join(ROOT, 'public');
const API = path.join(ROOT, 'api');
const PORT = process.env.PORT || 8080;

const MIME = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.svg':'image/svg+xml','.json':'application/json; charset=utf-8','.webmanifest':'application/manifest+json; charset=utf-8','.xml':'application/xml; charset=utf-8','.txt':'text/plain; charset=utf-8'};
const ERUDA = '<script src="https://cdn.jsdelivr.net/npm/eruda"></script><script>eruda.init();</script>';
const DEVSW = "self.addEventListener('install',()=>self.skipWaiting());self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.map(x=>caches.delete(x)))).then(()=>self.clients.claim()))});self.addEventListener('fetch',e=>{if(e.request.method!=='GET')return;e.respondWith(fetch(e.request).catch(()=>caches.match(e.request)))});";

const PREVIEW = `<!doctype html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Превью адаптации — Хроматека</title>
<style>body{margin:0;font:14px system-ui,Roboto,sans-serif;background:#0b0f2b;color:#eef0ff}
.bar{position:sticky;top:0;display:flex;gap:6px;flex-wrap:wrap;align-items:center;padding:8px;background:#10163f;border-bottom:1px solid #39408a}
button,select{background:#1a2158;color:#eef0ff;border:1px solid #39408a;border-radius:8px;padding:8px 10px;font:inherit}
button.on{background:#0e9aa7;color:#04202a;border-color:#0e9aa7}
#wrap{display:flex;justify-content:flex-start;overflow:auto;padding:10px}
iframe{border:1px solid #39408a;border-radius:10px;background:#fff;height:76vh;flex:0 0 auto}
#w{color:#e8a020;font-weight:700}input[type=range]{width:150px}</style></head><body>
<div class="bar">
<button data-w="360">360</button><button data-w="390">390</button><button data-w="412" class="on">412</button><button data-w="768">768</button><button data-w="1024">1024</button><button data-w="1280">1280</button>
<input id="r" type="range" min="320" max="1440" value="412"><span id="w">412px</span>
<select id="p"><option value="/">Главная</option><option value="/machines">Оборудование</option><option value="/recipes">Рецептуры</option><option value="/lab">Лаборатория</option><option value="/admin">Админ</option></select>
</div>
<div id="wrap"><iframe id="f" src="/" style="width:412px"></iframe></div>
<script>
var f=document.getElementById('f'),r=document.getElementById('r'),w=document.getElementById('w');
function set(v){v=Math.max(320,Math.min(1440,v));f.style.width=v+'px';w.textContent=v+'px';r.value=v;
document.querySelectorAll('[data-w]').forEach(function(b){b.classList.toggle('on',+b.dataset.w===v)});}
document.querySelectorAll('[data-w]').forEach(function(b){b.onclick=function(){set(+b.dataset.w)}});
r.oninput=function(){set(+r.value)};
document.getElementById('p').onchange=function(e){f.src=e.target.value};
set(412);
</script></body></html>`;

http.createServer(async (req, res) => {
  try {
    const u = new URL(req.url, 'http://localhost');
    const p = decodeURIComponent(u.pathname);

    if (p === '/_preview') { res.writeHead(200, {'Content-Type':'text/html; charset=utf-8'}); return res.end(PREVIEW); }
    if (p === '/__devsw.js') { res.writeHead(200, {'Content-Type':'text/javascript; charset=utf-8','Cache-Control':'no-store'}); return res.end(DEVSW); }

    if (p.startsWith('/api/')) {
      const name = p.slice(5).replace(/[^a-z0-9_-]/gi, '');
      const file = path.join(API, name + '.js');
      const st = await fs.stat(file).catch(() => null);
      if (!st) { res.writeHead(404, {'Content-Type':'application/json'}); return res.end('{"error":"no such endpoint"}'); }
      const orig = res.setHeader.bind(res);
      res.setHeader = (k, v) => orig(k, String(k).toLowerCase() === 'set-cookie'
        ? (Array.isArray(v) ? v : [v]).map(s => String(s).replace(/;\s*Secure/gi, '')) : v);
      res.status = c => { res.statusCode = c; return res; };
      const mod = await import(pathToFileURL(file).href + '?v=' + st.mtimeMs);
      return mod.default(req, res);
    }

    let file = path.join(PUB, p === '/' ? '/index.html' : p);
    if (!path.extname(file)) file += '.html';
    if (!file.startsWith(PUB)) { res.writeHead(403); return res.end('forbidden'); }
    let data = await fs.readFile(file).catch(() => null);
    if (!data) { res.writeHead(404, {'Content-Type':'text/html; charset=utf-8'}); return res.end('<h1>404</h1><p><a href="/">На главную</a></p>'); }
    const ext = path.extname(file);
    const type = MIME[ext] || 'application/octet-stream';
    let out = data;
    if (ext === '.html' && req.headers['sec-fetch-dest'] !== 'iframe' && !u.searchParams.has('noeruda')) {
      out = Buffer.from(data.toString('utf8').replace('</body>', ERUDA + '</body>'));
    }
    res.writeHead(200, {'Content-Type':type, 'Cache-Control':'no-store'});
    res.end(out);
  } catch (e) {
    res.writeHead(500, {'Content-Type':'text/plain; charset=utf-8'});
    res.end('Ошибка сервера: ' + e.message);
  }
}).listen(PORT, '0.0.0.0', () => {
  console.log('\n  ХРОМАТЕКА — локальный сервер запущен');
  console.log('  Сайт:            http://localhost:' + PORT);
  console.log('  Тестер адаптации: http://localhost:' + PORT + '/_preview');
  console.log('  Админка:         http://localhost:' + PORT + '/admin  (admin / change-me-now)');
  console.log('  Стоп: CTRL + c\n');
});
