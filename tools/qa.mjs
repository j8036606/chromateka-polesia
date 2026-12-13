import {spawn} from 'node:child_process';
import net from 'node:net';
const free=start=>new Promise(res=>{
 const tryPort=p=>{
  const s=net.createServer();
  s.once('error',()=>tryPort(p+1));
  s.once('listening',()=>s.close(()=>res(p)));
  s.listen(p,'127.0.0.1');
 };
 tryPort(start);
});
const port=await free(8080);
const BASE='http://localhost:'+port;
const srv=spawn(process.execPath,['dev-server.mjs'],{env:{...process.env,PORT:String(port)},stdio:'ignore'});
let done=false;
const stop=()=>{
 if(done)return;done=true;
 try{srv.kill();}catch{}
 if(process.platform==='win32'){try{spawn('taskkill',['/pid',String(srv.pid),'/T','/F'],{stdio:'ignore'});}catch{}}
};
process.on('exit',stop);process.on('SIGINT',()=>{stop();process.exit(130);});
let up=false;
for(let i=0;i<60;i++){
 try{const r=await fetch(BASE+'/');if(r.ok){up=true;break;}}catch{}
 await new Promise(r=>setTimeout(r,250));
}
if(!up){console.log('FAIL: сервер не поднялся на '+BASE);stop();process.exit(1);}
console.log('QA: сервер '+BASE+' (порт '+port+')');
const test=spawn(process.execPath,['tools/smoke.mjs'],{env:{...process.env,BASE},stdio:'inherit'});
const code=await new Promise(r=>test.on('close',r));
stop();
await new Promise(r=>setTimeout(r,300));
process.exit(code);
