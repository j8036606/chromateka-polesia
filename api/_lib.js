import crypto from 'node:crypto';
const SECRET=process.env.AUTH_SECRET||'dev-secret-change';
export const json=(res,d,s=200)=>{res.status(s).setHeader('Content-Type','application/json; charset=utf-8');res.end(JSON.stringify(d));};
export const body=req=>new Promise(r=>{let b='';req.on('data',c=>b+=c);req.on('end',()=>{try{r(JSON.parse(b||'{}'))}catch{r({})}});});
const sign=v=>crypto.createHmac('sha256',SECRET).update(v).digest('hex');
export function setSession(res,user){const v=user+'.'+Date.now();res.setHeader('Set-Cookie','sess='+v+'.'+sign(v)+'; HttpOnly; Secure; SameSite=Strict; Path=/; Max-Age=86400');}
export function clearSession(res){res.setHeader('Set-Cookie','sess=; HttpOnly; Secure; SameSite=Strict; Path=/; Max-Age=0');}
export function session(req){const c=(req.headers.cookie||'').split(';').find(x=>x.trim().startsWith('sess='));if(!c)return null;const v=c.trim().slice(5);const i=v.lastIndexOf('.');if(i<0)return null;const payload=v.slice(0,i),sig=v.slice(i+1);if(sign(payload)!==sig)return null;const[user,ts]=payload.split('.');if(Date.now()-+ts>86400000)return null;return{user,csrf:sign('csrf'+payload)};}
export const clean=s=>String(s??'').replace(/[<>]/g,'').slice(0,200);
const mem=globalThis.__store||(globalThis.__store={recipes:[{id:1,name:'Программа 6',tone:'светлый',fix:'20 мин'},{id:2,name:'Программа 10',tone:'средний',fix:'40 мин'},{id:3,name:'Программа 12',tone:'тёмный',fix:'60 мин'}]});
const U=process.env.UPSTASH_REDIS_REST_URL,T=process.env.UPSTASH_REDIS_REST_TOKEN;
async function redis(cmd){const r=await fetch(U,{method:'POST',headers:{Authorization:'Bearer '+T,'Content-Type':'application/json'},body:JSON.stringify(cmd)});const j=await r.json();return j.result;}
export async function getRecipes(){if(U&&T){const v=await redis(['GET','recipes']);return v?JSON.parse(v):mem.recipes;}return mem.recipes;}
export async function setRecipes(items){if(U&&T){await redis(['SET','recipes',JSON.stringify(items)]);return;}mem.recipes=items;}
const buckets=new Map();
export function rate(ip,key,max,ms){const k=ip+key;const b=buckets.get(k)||{n:0,t:Date.now()};if(Date.now()-b.t>ms){b.n=0;b.t=Date.now();}b.n++;buckets.set(k,b);return b.n<=max;}
export const ip=req=>(req.headers['x-forwarded-for']||'').split(',')[0]||'ip';
