import http from 'node:http';
import fs from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath,pathToFileURL} from 'node:url';
const ROOT=path.dirname(fileURLToPath(import.meta.url));
const PUB=path.join(ROOT,'public'),API=path.join(ROOT,'api'),PORT=process.env.PORT||3000;
const MIME={'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.mjs':'text/javascript; charset=utf-8','.svg':'image/svg+xml','.json':'application/json; charset=utf-8','.webmanifest':'application/manifest+json; charset=utf-8','.xml':'application/xml; charset=utf-8','.txt':'text/plain; charset=utf-8'};
const SEC={'Content-Security-Policy':"default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; connect-src 'self'; font-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'",'X-Content-Type-Options':'nosniff','X-Frame-Options':'DENY','Referrer-Policy':'strict-origin-when-cross-origin','Cross-Origin-Opener-Policy':'same-origin','Cross-Origin-Resource-Policy':'same-origin','Permissions-Policy':'camera=(), microphone=(), geolocation=()'};
http.createServer(async(req,res)=>{
 try{
  const u=new URL(req.url,'http://localhost'),p=decodeURIComponent(u.pathname);
  if(p.startsWith('/api/')){
   const name=p.slice(5).replace(/[^a-z0-9_-]/gi,''),file=path.join(API,name+'.js');
   const st=await fs.stat(file).catch(()=>null);
   if(!st){res.writeHead(404,{'Content-Type':'application/json',...SEC});return res.end('{"error":"not found"}');}
   const orig=res.setHeader.bind(res);
   res.setHeader=(k,v)=>orig(k,String(k).toLowerCase()==='set-cookie'?(Array.isArray(v)?v:[v]).map(s=>String(s).replace(/;\s*Secure/gi,'')):v);
   res.status=c=>{res.statusCode=c;return res;};
   const mod=await import(pathToFileURL(file).href+'?v='+st.mtimeMs);
   return mod.default(req,res);
  }
  let file=path.join(PUB,p==='/'?'/index.html':p);
  if(!path.extname(file))file+='.html';
  if(!file.startsWith(PUB)){res.writeHead(403,SEC);return res.end('forbidden');}
  const data=await fs.readFile(file).catch(()=>null);
  if(!data){res.writeHead(404,{'Content-Type':'text/html; charset=utf-8',...SEC});return res.end('<!doctype html><html lang="ru"><meta charset="utf-8"><title>404</title><h1>404</h1><p><a href="/">На главную</a></p>');}
  const ext=path.extname(file);
  const cache=ext==='.html'?'no-cache':p==='/sw.js'?'no-store':'public, max-age=3600';
  res.writeHead(200,{'Content-Type':MIME[ext]||'application/octet-stream','Cache-Control':cache,...SEC});
  res.end(data);
 }catch(e){res.writeHead(500,{'Content-Type':'text/plain; charset=utf-8'});res.end('server error');}
}).listen(PORT,'0.0.0.0',()=>console.log('Хроматека · production server on :'+PORT));
