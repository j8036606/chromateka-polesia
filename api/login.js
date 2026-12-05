import {json,body,setSession,rate,ip,clean} from './_lib.js';
export default async function(req,res){if(req.method!=='POST')return json(res,{error:'method'},405);
 if(!rate(ip(req),'login',5,60000))return json(res,{error:'rate'},429);
 const {user,pass}=await body(req);
 if(clean(user)===(process.env.ADMIN_USER||'admin')&&String(pass)===(process.env.ADMIN_PASS||'change-me-now')){setSession(res,clean(user));return json(res,{ok:true});}
 return json(res,{error:'bad credentials'},401);}
