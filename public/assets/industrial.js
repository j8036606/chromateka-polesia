/* Промышленный слой оператора: цифровая клавиатура, тактильный отклик,
   сигналы аварий, автосохранение, защита от закрытия, автономный режим. */
(function(){
'use strict';
var SIG_KEY='chroma.signal', AUTO_PREFIX='chroma.autosave.';
var sig={on:true};
try{var s=JSON.parse(localStorage.getItem(SIG_KEY));if(s&&typeof s.on==='boolean')sig=s;}catch(e){}
var saveSig=function(){try{localStorage.setItem(SIG_KEY,JSON.stringify(sig));}catch(e){}};

/* --- тактильный отклик --- */
var PAT={tap:[12],ok:[10,40,18],warn:[26,60,26],error:[45,80,45,80,70],tick:[6]};
function buzz(kind){
 if(!sig.on)return;
 try{if(navigator.vibrate)navigator.vibrate(PAT[kind]||PAT.tap);}catch(e){}
}
/* --- звуковой сигнал аварий (WebAudio, без внешних файлов) --- */
var actx=null;
function audio(){
 if(!sig.on)return null;
 try{
  if(!actx){var AC=window.AudioContext||window.webkitAudioContext;if(!AC)return null;actx=new AC();}
  if(actx.state==='suspended')actx.resume();
  return actx;
 }catch(e){return null;}
}
function alarm(kind){
 var ctx=audio();if(!ctx)return;
 var seq=kind==='error'?[[880,0,.13],[660,.16,.13],[880,.32,.16]]:kind==='warn'?[[620,0,.11],[520,.14,.13]]:[[720,0,.07]];
 try{
  seq.forEach(function(n){
   var o=ctx.createOscillator(),g=ctx.createGain(),t=ctx.currentTime+n[1];
   o.type='square';o.frequency.value=n[0];
   g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(.055,t+.012);
   g.gain.exponentialRampToValueAtTime(.0008,t+n[2]);
   o.connect(g);g.connect(ctx.destination);o.start(t);o.stop(t+n[2]+.02);
  });
 }catch(e){}
}
function feedback(kind){buzz(kind);if(kind==='error'||kind==='warn')alarm(kind);}

/* --- элементы шапки --- */
function header(){return document.querySelector('header');}
function ensureControls(){
 var h=header();if(!h)return;
 if(!h.querySelector('.sig-toggle')){
  var b=document.createElement('button');
  b.type='button';b.className='sig-toggle';b.setAttribute('aria-label','Сигналы: вибрация и звук');
  b.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path class="sig-w" d="M4 9v6h3l5 4V5L7 9H4z"/><path class="sig-w" d="M16.5 8.5a5 5 0 0 1 0 7"/><path class="sig-x" d="M4 9v6h3l5 4V5L7 9H4z"/><path class="sig-x" d="M16 9l5 6M21 9l-5 6"/></svg><span class="sig-t">Сигнал</span>';
  var cmd=h.querySelector('.cmdk');
  if(cmd)h.insertBefore(b,cmd);else h.appendChild(b);
 }
 if(!h.querySelector('.ts-link')){
  var a=document.createElement('a');
  a.className='ts-link';a.href='/techsheet';a.setAttribute('aria-label','Технологический лист крашения');
  a.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/><path d="M9 12h7M9 16h5"/></svg><span class="ts-t">Техлист</span>';
  var sigb=h.querySelector('.sig-toggle');
  if(sigb)h.insertBefore(a,sigb);else h.appendChild(a);
 }
 if(!h.querySelector('.net-pill')){
  var p=document.createElement('span');p.className='net-pill';p.setAttribute('role','status');
  h.appendChild(p);
 }
 syncSig();syncNet();
}
function syncSig(){
 var b=document.querySelector('.sig-toggle');if(!b)return;
 b.dataset.on=sig.on?'1':'0';
 b.setAttribute('aria-pressed',String(sig.on));
 b.title=sig.on?'Сигналы включены — нажмите, чтобы отключить всё':'Сигналы отключены — нажмите, чтобы включить';
 var t=b.querySelector('.sig-t');if(t)t.textContent=sig.on?'Сигнал вкл':'Сигнал выкл';
}
function syncNet(){
 var p=document.querySelector('.net-pill');if(!p)return;
 var on=navigator.onLine!==false;
 p.dataset.state=on?'on':'off';
 p.textContent=on?'Онлайн':'Офлайн';
 p.title=on?'Связь с сервером есть':'Автономный режим: данные из кэша устройства';
}

/* --- аварийная лента --- */
function strip(){
 var el=document.getElementById('alarm-strip');
 if(el)return el;
 el=document.createElement('div');el.id='alarm-strip';el.setAttribute('role','alert');
 el.innerHTML='<div class="as-row"><b>КРИТИЧНО</b><ul></ul><button type="button" data-as="hide">Скрыть</button></div>';
 var h=header();
 if(h&&h.parentNode)h.parentNode.insertBefore(el,h.nextSibling);else document.body.insertBefore(el,document.body.firstChild);
 return el;
}
var lastSig='',dismissed='';
function critical(){
 var msgs=[];
 document.querySelectorAll('.finding.error, .finding.crit').forEach(function(n){
  var t=(n.textContent||'').replace(/\s+/g,' ').trim();
  if(t&&msgs.length<4)msgs.push(t.slice(0,150));
 });
 document.querySelectorAll('.cx-note.bad').forEach(function(n){
  var t=(n.textContent||'').trim();if(t&&msgs.length<6)msgs.push(t);
 });
 var ft=document.querySelector('[data-c="ftemp"], #ftemp, [data-f="temp"]');
 if(ft&&parseFloat(ft.value)>98)msgs.push('Температура выше 98 °C — проверьте паспорт аппарата');
 var ca=document.querySelector('[data-c="caustic"], #caustic, [data-f="caustic"]');
 if(ca&&parseFloat(ca.value)>6)msgs.push('Передозировка щёлочи: '+ca.value+' г/л (норма ≤ 6 г/л)');
 var dy=document.querySelector('[data-c="dye"], #dye');
 if(dy&&parseFloat(dy.value)>10)msgs.push('Доза красителя '+dy.value+' % owf выше 10 % — проверьте рецептурную карту');
 return msgs;
}
function watchCritical(){
 var msgs=critical(),s=msgs.join('|'),el=strip();
 if(!msgs.length){el.classList.remove('on');document.body.removeAttribute('data-critical');lastSig='';dismissed='';return;}
 document.body.dataset.critical='1';
 if(s!==lastSig){lastSig=s;feedback('error');dismissed='';}
 if(dismissed===s){el.classList.remove('on');return;}
 el.querySelector('ul').innerHTML=msgs.map(function(m){
  return '<li>'+m.replace(/[&<>]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;'}[c];})+'</li>';
 }).join('');
 el.classList.add('on');
}

/* --- цифровая клавиатура для всех числовых полей --- */
function harden(root){
 (root||document).querySelectorAll('input[type="number"]').forEach(function(i){
  if(i.dataset.numHardened==='1')return;
  i.setAttribute('inputmode','decimal');
  i.setAttribute('pattern','[0-9]*');
  i.setAttribute('step','any');
  i.setAttribute('enterkeyhint','done');
  i.setAttribute('autocomplete','off');
  i.dataset.numHardened='1';
 });
 (root||document).querySelectorAll('form').forEach(function(f){
  if(!f.hasAttribute('novalidate'))f.setAttribute('novalidate','');
 });
}

/* --- автосохранение форм --- */
function keyOf(f){
 var id=f.id||'form';
 var tag=f.dataset.id||f.dataset.col||f.dataset.i||'';
 return AUTO_PREFIX+id+(tag?':'+tag:'');
}
function chipFor(f){
 var c=f.parentNode&&f.parentNode.querySelector('.autosave-chip[data-for="'+(f.id||'form')+'"]');
 if(c)return c;
 c=document.createElement('div');c.className='autosave-chip';c.dataset.for=f.id||'form';
 c.innerHTML='<span class="ac-t"></span><button type="button" data-ac="clear">Очистить черновик</button>';
 if(f.parentNode)f.parentNode.insertBefore(c,f.nextSibling);
 return c;
}
function stamp(){var d=new Date();return String(d.getHours()).padStart(2,'0')+':'+String(d.getMinutes()).padStart(2,'0')+':'+String(d.getSeconds()).padStart(2,'0');}
var WATCH=['calc','cxform','cform','stepform','dform','noteform','catform','mform','rf','tsform'];
function forms(){return WATCH.map(function(id){return document.getElementById(id);}).filter(Boolean);}
var dirty=false,savedAt={};
function saveForm(f){
 var data={};
 f.querySelectorAll('input,select,textarea').forEach(function(i){
  var k=i.dataset.f||i.dataset.c||i.id;if(!k)return;
  data[k]=i.type==='checkbox'?i.checked:i.value;
 });
 try{localStorage.setItem(keyOf(f),JSON.stringify({t:Date.now(),v:data}));}catch(e){}
 savedAt[f.id||'form']=stamp();
 var c=chipFor(f);c.dataset.state='saved';
 c.querySelector('.ac-t').textContent='Черновик сохранён '+savedAt[f.id||'form'];
 dirty=true;
}
function restoreForm(f){
 var raw=null;try{raw=JSON.parse(localStorage.getItem(keyOf(f)));}catch(e){}
 if(!raw||!raw.v)return false;
 var applied=false;
 f.querySelectorAll('input,select,textarea').forEach(function(i){
  var k=i.dataset.f||i.dataset.c||i.id;if(!k||!(k in raw.v))return;
  if(i.type==='checkbox')i.checked=!!raw.v[k];else i.value=raw.v[k];
  applied=true;
 });
 if(applied){
  var c=chipFor(f);c.dataset.state='restored';
  c.querySelector('.ac-t').textContent='Черновик восстановлен';
  f.dispatchEvent(new Event('input',{bubbles:true}));
  if(f.id==='calc'||f.id==='tsform')f.dispatchEvent(new Event('submit',{bubbles:true,cancelable:true}));
 }
 return applied;
}
var seen={};
function attachForms(){
 forms().forEach(function(f){
  var k=keyOf(f);
  if(seen[k])return;
  seen[k]=1;
  restoreForm(f);
  f.addEventListener('input',function(){clearTimeout(f._as);f._as=setTimeout(function(){saveForm(f);},400);});
  f.addEventListener('submit',function(){dirty=false;setTimeout(function(){saveForm(f);dirty=false;},60);});
 });
}

/* --- Service Worker: регистрация и обновление --- */
var waiting=null;
function offerUpdate(){
 var h=header();if(!h||h.querySelector('.upd-btn'))return;
 var b=document.createElement('button');b.type='button';b.className='upd-btn';b.textContent='Обновить';
 b.addEventListener('click',function(){
  buzz('ok');
  if(waiting)waiting.postMessage({type:'SKIP_WAITING'});
  else location.reload();
 });
 h.appendChild(b);
}
function registerSW(){
 if(!('serviceWorker' in navigator))return;
 navigator.serviceWorker.register('/sw.js',{scope:'/'}).then(function(reg){
  if(reg.waiting&&navigator.serviceWorker.controller){waiting=reg.waiting;offerUpdate();}
  reg.addEventListener('updatefound',function(){
   var nw=reg.installing;if(!nw)return;
   nw.addEventListener('statechange',function(){
    if(nw.state==='installed'&&navigator.serviceWorker.controller){waiting=nw;offerUpdate();}
   });
  });
 }).catch(function(){});
 var reloaded=false;
 navigator.serviceWorker.addEventListener('controllerchange',function(){
  if(reloaded)return;reloaded=true;location.reload();
 });
}

/* --- делегированные события --- */
document.addEventListener('click',function(e){
 var sg=e.target.closest('.sig-toggle');
 if(sg){sig.on=!sig.on;saveSig();syncSig();if(sig.on){buzz('ok');alarm('ok');}return;}
 var as=e.target.closest('[data-as="hide"]');
 if(as){dismissed=lastSig;strip().classList.remove('on');buzz('tap');return;}
 var ac=e.target.closest('[data-ac="clear"]');
 if(ac){
  var chip=ac.closest('.autosave-chip'),id=chip&&chip.dataset.for;
  Object.keys(localStorage).forEach(function(k){
   if(k.indexOf(AUTO_PREFIX)===0&&(!id||k.indexOf(AUTO_PREFIX+id)===0))localStorage.removeItem(k);
  });
  chip.dataset.state='';chip.querySelector('.ac-t').textContent='Черновик удалён';
  buzz('warn');return;
 }
 var act=e.target.closest('[data-act]');
 if(act){
  var a=act.dataset.act||'';
  if(/del|reset|reseed|randomize/.test(a))buzz('warn');
  else if(/fix|reval|ver|restore|bulk/.test(a))feedback('ok');
  else buzz('tap');
  return;
 }
 if(e.target.closest('.btn')||e.target.closest('.pl-item')||e.target.closest('.tile'))buzz('tap');
},true);
var lastTick=0;
document.addEventListener('input',function(e){
 var t=e.target;
 if(t&&t.type==='range'){var n=Date.now();if(n-lastTick>90){lastTick=n;buzz('tick');}}
},true);
document.addEventListener('change',function(e){
 if(e.target&&e.target.tagName==='SELECT')buzz('tap');
},true);
window.addEventListener('online',function(){syncNet();buzz('ok');});
window.addEventListener('offline',function(){syncNet();feedback('warn');});
window.addEventListener('beforeunload',function(e){
 if(!dirty)return;
 var f=document.getElementById('stepform')||document.getElementById('dform');
 if(!f)return;
 e.preventDefault();e.returnValue='';return '';
});
document.addEventListener('keydown',function(e){
 if(e.key==='Enter'&&e.target&&e.target.tagName==='INPUT'&&e.target.type==='number'){
  var f=e.target.closest('form');
  if(f&&(f.id==='calc'||f.id==='cxform'||f.id==='tsform')){buzz('ok');}
 }
});

/* --- запуск и наблюдение за динамическим DOM --- */
var raf=0;
function tick(){
 if(raf)return;
 raf=requestAnimationFrame(function(){raf=0;harden();attachForms();watchCritical();});
}
function boot(){
 ensureControls();harden();attachForms();registerSW();tick();
 new MutationObserver(tick).observe(document.body,{childList:true,subtree:true});
}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',boot);else boot();
window.ChromaIndustrial={buzz:buzz,feedback:feedback,harden:harden,critical:critical,signal:sig};
})();
