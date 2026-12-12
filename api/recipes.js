import {json,body,session,getRecipes,setRecipes,clean,rate,ip,uid,insecureBoot} from './_lib.js';
export default async function(req,res){
 if(req.method==='GET')return json(res,{items:await getRecipes()});
 if(insecureBoot())return json(res,{error:'Сервер не настроен'},503);
 const s=session(req);if(!s)return json(res,{error:'auth'},401);
 if(!req.headers['x-csrf']||!String(req.headers['x-csrf']).length||req.headers['x-csrf']!==s.csrf)return json(res,{error:'csrf'},403);
 const origin=req.headers.origin;
 if(origin){try{if(new URL(origin).host!==req.headers.host)return json(res,{error:'origin'},403);}catch{return json(res,{error:'origin'},403);}}
 if(!rate(ip(req),'write',30,60000))return json(res,{error:'rate'},429);
 let items=await getRecipes();
 if(req.method==='POST'){
  const b=await body(req);const name=clean(b.name),tone=clean(b.tone),fix=clean(b.fix);
  if(!name||!tone)return json(res,{error:'Поля name и tone обязательны'},400);
  if(items.length>=500)return json(res,{error:'Достигнут лимит 500 записей'},400);
  items=items.concat([{id:uid(),name,tone,fix}]);
 }else if(req.method==='DELETE'){
  const id=clean(new URL(req.url,'http://x').searchParams.get('id'));
  if(!id)return json(res,{error:'id обязателен'},400);
  items=items.filter(x=>String(x.id)!==id);
 }else return json(res,{error:'method'},405);
 await setRecipes(items);return json(res,{ok:true,items});}
