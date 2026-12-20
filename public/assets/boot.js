/* Гарантия offline-first на /admin и /studio + индикатор локального режима */
(function(){
 var gated=/^\/(admin|studio)(\/|$)/.test(location.pathname);
 if('serviceWorker' in navigator){
  navigator.serviceWorker.register('/sw.js').then(function(){
   if(gated&&!navigator.serviceWorker.controller&&!sessionStorage.getItem('chroma.boot')){
    navigator.serviceWorker.ready.then(function(){
     sessionStorage.setItem('chroma.boot','1');location.reload();
    });
   }
  }).catch(function(){});
 }
 if(!gated)return;
 function badge(txt){
  if(document.getElementById('localbadge'))return;
  var d=document.createElement('div');d.id='localbadge';d.setAttribute('role','status');
  d.style.cssText='position:fixed;left:50%;transform:translateX(-50%);bottom:14px;z-index:70;display:flex;gap:10px;align-items:center;'
   +'background:linear-gradient(120deg,#14453D,#1FA98F);color:#fff;border:1px solid #1FA98F;border-radius:999px;'
   +'padding:8px 14px;font:600 12.5px/1.2 system-ui,sans-serif;box-shadow:0 10px 30px rgba(0,0,0,.5);max-width:92vw';
  var s=document.createElement('span');s.textContent=txt;d.appendChild(s);
  var b=document.createElement('button');b.type='button';b.textContent='✕';b.setAttribute('aria-label','Скрыть');
  b.style.cssText='background:rgba(255,255,255,.18);border:0;color:#fff;border-radius:50%;width:22px;height:22px;cursor:pointer;font-size:12px';
  b.onclick=function(){d.remove();};d.appendChild(b);
  document.body.appendChild(d);
 }
 function probe(){
  fetch('/api/me',{cache:'no-store'}).then(function(r){return r.json();}).then(function(j){
   if(j&&j.mode==='local')badge(j.setup?'Локальный режим · задайте логин и пароль — они сохранятся только в этом браузере':'Локальный режим · данные только в этом браузере');
  }).catch(function(){});
 }
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',function(){setTimeout(probe,400);});
 else setTimeout(probe,400);
})();
