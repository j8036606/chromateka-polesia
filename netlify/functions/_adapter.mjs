/* Мост Vercel-style (req,res) → Netlify Functions v2 (Request → Response) */
import {Readable} from 'node:stream';
export function adapt(handler){
 return async function(request){
  const url=new URL(request.url);
  const raw=(request.method==='GET'||request.method==='HEAD')?'':await request.text();
  const req=Readable.from(raw?[Buffer.from(raw,'utf8')]:[]);
  req.method=request.method;
  req.url=url.pathname+url.search;
  req.headers={};
  request.headers.forEach((v,k)=>{req.headers[k.toLowerCase()]=v;});
  if(!req.headers.host)req.headers.host=url.host;
  const headers={},chunks=[];
  const res={
   statusCode:200,
   status(c){this.statusCode=c;return this;},
   setHeader(k,v){headers[String(k).toLowerCase()]=v;return this;},
   getHeader(k){return headers[String(k).toLowerCase()];},
   removeHeader(k){delete headers[String(k).toLowerCase()];},
   write(c){if(c!=null)chunks.push(Buffer.from(c));return true;},
   end(c){if(c!=null)chunks.push(Buffer.from(c));return this;},
   writeHead(c,h){this.statusCode=c;if(h)for(const k in h)this.setHeader(k,h[k]);return this;}
  };
  try{await handler(req,res);}
 catch(e){
   return new Response(JSON.stringify({error:'Внутренняя ошибка сервера'}),
    {status:500,headers:{'content-type':'application/json; charset=utf-8'}});
  }
  const body=Buffer.concat(chunks);
  return new Response(body.length?body:null,{status:res.statusCode||200,headers});
 };
}
