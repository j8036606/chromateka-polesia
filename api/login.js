import {json,body,setSession,rate,ip,clean,safeEqual,insecureBoot} from './_lib.js';
export default async function(req,res){
 if(req.method!=='POST')return json(res,{error:'method'},405);
 if(insecureBoot())return json(res,{error:'Сервер не настроен: задайте AUTH_SECRET и ADMIN_PASS в переменных окружения'},503);
 if(!rate(ip(req),'login',5,60000))return json(res,{error:'Слишком много попыток, подождите минуту'},429);
 const {user,pass}=await body(req);
 const U=process.env.ADMIN_USER||'admin',P=process.env.ADMIN_PASS||'change-me-now';
 const ok=safeEqual(clean(user),U)&&safeEqual(String(pass||''),P);
 if(ok){setSession(res,clean(user));return json(res,{ok:true});}
 await new Promise(r=>setTimeout(r,250));
 return json(res,{error:'Неверный логин или пароль'},401);}
