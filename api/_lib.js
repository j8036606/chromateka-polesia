import crypto from 'node:crypto';
const SECRET=process.env.AUTH_SECRET||'';
const PROD=!!process.env.VERCEL||process.env.NODE_ENV==='production';
export const insecureBoot=()=>PROD&&(!SECRET||SECRET.length<16||!process.env.ADMIN_PASS||process.env.ADMIN_PASS==='change-me-now');
const key=()=>SECRET||'dev-only-secret-not-for-production';
export const json=(res,d,s=200)=>{res.status(s).setHeader('Content-Type','application/json; charset=utf-8');res.setHeader('Cache-Control','no-store');res.end(JSON.stringify(d));};
export const body=req=>new Promise(r=>{let b='',n=0;req.on('data',c=>{n+=c.length;if(n>65536){req.destroy();r({});return;}b+=c;});req.on('end',()=>{try{r(JSON.parse(b||'{}'))}catch{r({})}});req.on('error',()=>r({}));});
const sign=v=>crypto.createHmac('sha256',key()).update(v).digest('hex');
export function safeEqual(a,b){const x=Buffer.from(String(a)),y=Buffer.from(String(b));if(x.length!==y.length)return false;return crypto.timingSafeEqual(x,y);}
export function setSession(res,user){const v=user+'|'+Date.now();res.setHeader('Set-Cookie','sess='+v+'|'+sign(v)+'; HttpOnly; Secure; SameSite=Strict; Path=/; Max-Age=86400');}
export function clearSession(res){res.setHeader('Set-Cookie','sess=; HttpOnly; Secure; SameSite=Strict; Path=/; Max-Age=0');}
export function session(req){
 const c=(req.headers.cookie||'').split(';').find(x=>x.trim().startsWith('sess='));if(!c)return null;
 const p=c.trim().slice(5).split('|');if(p.length!==3)return null;
 if(!safeEqual(sign(p[0]+'|'+p[1]),p[2]))return null;
 const ts=Number(p[1]);if(!Number.isFinite(ts)||Date.now()-ts>86400000||Date.now()<ts-60000)return null;
 return{user:p[0],csrf:sign('csrf'+p[0]+'|'+p[1])};}
export const clean=s=>String(s??'').replace(/[<>"'`|\\]/g,'').trim().slice(0,200);
export const num=(v,min,max)=>{const n=Number(v);return Number.isFinite(n)?Math.min(max,Math.max(min,n)):min;};
const mem=globalThis.__store||(globalThis.__store={recipes:[{id:'r6',name:'Программа 6',tone:'светлый',fix:'20 мин'},{id:'r10',name:'Программа 10',tone:'средний',fix:'40 мин'},{id:'r12',name:'Программа 12',tone:'тёмный',fix:'60 мин'}]});
const U=process.env.UPSTASH_REDIS_REST_URL,T=process.env.UPSTASH_REDIS_REST_TOKEN;
async function redis(cmd){const r=await fetch(U,{method:'POST',headers:{Authorization:'Bearer '+T,'Content-Type':'application/json'},body:JSON.stringify(cmd),signal:AbortSignal.timeout(4000)});const j=await r.json();return j.result;}
export async function getRecipes(){if(U&&T){try{const v=await redis(['GET','recipes']);const a=v?JSON.parse(v):null;if(Array.isArray(a))return a;}catch{}}return mem.recipes;}
export async function setRecipes(items){mem.recipes=items;if(U&&T){try{await redis(['SET','recipes',JSON.stringify(items)]);}catch{}}}
export const uid=()=>'r'+crypto.randomBytes(4).toString('hex');
const buckets=new Map();
export function rate(ip,k,max,ms){const now=Date.now();
 if(buckets.size>4000)for(const[key,v]of buckets)if(now-v.t>ms)buckets.delete(key);
 const id=ip+k;const b=buckets.get(id)||{n:0,t:now};
 if(now-b.t>ms){b.n=0;b.t=now;}
 b.n++;buckets.set(id,b);return b.n<=max;}
export const ip=req=>String(req.headers['x-forwarded-for']||'').split(',')[0].trim().slice(0,45)||'local';
