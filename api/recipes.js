import {json,body,session,getRecipes,setRecipes,clean,rate,ip} from './_lib.js';
export default async function(req,res){
 if(req.method==='GET')return json(res,{items:await getRecipes()});
 const s=session(req);if(!s)return json(res,{error:'auth'},401);
 if((req.headers['x-csrf']||'')!==s.csrf)return json(res,{error:'csrf'},403);
 if(!rate(ip(req),'write',30,60000))return json(res,{error:'rate'},429);
 let items=await getRecipes();
 if(req.method==='POST'){const b=await body(req);items.push({id:Date.now()%100000,name:clean(b.name),tone:clean(b.tone),fix:clean(b.fix)});}
 if(req.method==='DELETE'){const id=+new URL(req.url,'http://x').searchParams.get('id');items=items.filter(x=>x.id!==id);}
 await setRecipes(items);json(res,{ok:true,items});}
