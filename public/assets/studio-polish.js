/* Хроматека · Студия — слой доводки интерфейса оператора.
   Не вмешивается в логику студии: только наблюдает и оформляет. */
(function(){
 var $=function(s){return document.querySelector(s);};
 var reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;

 /* 1. Убираем наследный аварийный баннер, перекрывающий шапку */
 function killBanner(){
  var nodes=document.querySelectorAll('body *');
  for(var i=0;i<nodes.length;i++){
   var el=nodes[i];
   if(el.id==='critbar'||el.closest('#agent,#palette,#drawer,#techsheet'))continue;
   var t=(el.textContent||'').trim();
   if(t.length>900||t.indexOf('КРИТИЧНО')!==0)continue;
   var s;try{s=getComputedStyle(el);}catch(e){continue;}
   if(s.position==='fixed'||s.position==='sticky'||s.position==='absolute'){el.remove();return true;}
  }
  return false;
 }

 /* 2. Компактная сводка замечаний с действиями */
 function bar(){
  var app=$('#app');if(!app)return null;
  var b=$('#critbar');
  if(!b){
   b=document.createElement('div');b.id='critbar';b.setAttribute('role','status');
   var ctl=$('#ctl');
   if(ctl&&ctl.parentNode===app)app.insertBefore(b,ctl);else app.appendChild(b);
  }
  return b;
 }
 function summary(){
  var panel=$('.spanel.on');var b=bar();if(!panel||!b)return;
  var errs=panel.querySelectorAll('.finding.error').length;
  var warns=panel.querySelectorAll('.finding.warn').length;
  var total=errs+warns;
  if(!total&&!panel.querySelector('.finding')){b.hidden=true;return;}
  b.hidden=false;
  b.classList.toggle('clean',errs===0);
  var title=errs?'Программа требует правок':(warns?'Есть предупреждения':'Замечаний нет');
  b.innerHTML='<span class="cb-t">'+title+'</span>'
   +(errs?'<span class="cb-n err">✕ '+errs+' критичных</span>':'')
   +(warns?'<span class="cb-n warn">▲ '+warns+' предупреждений</span>':'')
   +(!total?'<span class="cb-n ok">✓ соответствует правилам</span>':'')
   +'<span class="cb-sp"></span>'
   +(total?'<button class="btn sm ghost" type="button" data-cb="go">К замечаниям</button>':'')
   +(errs?'<button class="btn sm" type="button" data-cb="fix">Исправить всё</button>':'')
   +'<button class="cb-x" type="button" data-cb="hide" aria-label="Скрыть сводку">✕</button>';
 }
 document.addEventListener('click',function(e){
  var t=e.target.closest('[data-cb]');if(!t)return;
  var a=t.getAttribute('data-cb');
  if(a==='hide'){var b=$('#critbar');if(b)b.hidden=true;return;}
  if(a==='go'){var f=document.querySelector('.spanel.on .finding');
   if(f)f.scrollIntoView({behavior:reduce?'auto':'smooth',block:'center'});return;}
  if(a==='fix'){
   var btn=document.querySelector('.spanel.on [data-act="ed:fixall"],.spanel.on [data-act="fix"]');
   if(btn)btn.click();
  }
 });

 /* 3. Сворачивание длинного списка замечаний */
 function fold(){
  var panel=$('.spanel.on');if(!panel)return;
  var list=panel.querySelectorAll('.finding');
  if(list.length<6){var old=panel.querySelector('#foldbtn');if(old)old.remove();return;}
  var first=list[0];
  var wrap=first.parentNode;
  if(wrap&&!wrap.id)wrap.id='findwrap';
  if(panel.querySelector('#foldbtn'))return;
  var btn=document.createElement('button');
  btn.id='foldbtn';btn.type='button';btn.className='btn sm ghost';
  btn.textContent='Показать все замечания ('+list.length+')';
  btn.addEventListener('click',function(){
   var w=panel.querySelector('#findwrap')||wrap;
   var folded=w.classList.toggle('folded');
   btn.textContent=folded?'Показать все замечания ('+list.length+')':'Свернуть замечания';
  });
  var last=list[list.length-1];
  last.parentNode.insertBefore(btn,last.nextSibling);
  wrap.classList.add('folded');
 }

 /* 4. Подсказки прокрутки и автопоказ активной вкладки */
 function edges(el){
  if(!el)return;
  var max=el.scrollWidth-el.clientWidth;
  el.classList.toggle('at-start',el.scrollLeft<=2);
  el.classList.toggle('at-end',el.scrollLeft>=max-2||max<=0);
 }
 function tabsEdge(){
  var t=$('#tabs');if(!t)return;
  edges(t);
  var on=t.querySelector('button[aria-selected="true"]');
  if(on){
   var l=on.offsetLeft,r=l+on.offsetWidth;
   if(l<t.scrollLeft+8||r>t.scrollLeft+t.clientWidth-8)
    t.scrollTo({left:Math.max(0,l-24),behavior:reduce?'auto':'smooth'});
  }
 }
 function ctlEdge(){edges($('#ctl'));}

 /* 5. Мягкое появление панели при смене вкладки */
 function enter(){
  if(reduce)return;
  var p=$('.spanel.on');if(!p)return;
  p.classList.remove('enter');void p.offsetWidth;p.classList.add('enter');
 }

 var raf=0,lastTab='';
 function refresh(){
  if(raf)return;
  raf=requestAnimationFrame(function(){
   raf=0;
   killBanner();
   var on=document.querySelector('#tabs button[aria-selected="true"]');
   var id=on?on.getAttribute('data-t'):'';
   if(id!==lastTab){lastTab=id;enter();tabsEdge();}
   summary();fold();ctlEdge();
  });
 }
 if('MutationObserver' in window){
  new MutationObserver(refresh).observe(document.documentElement,{childList:true,subtree:true,attributes:true,attributeFilter:['aria-selected','class']});
 }
 addEventListener('resize',function(){tabsEdge();ctlEdge();},{passive:true});
 addEventListener('scroll',ctlEdge,{passive:true});
 document.addEventListener('scroll',function(e){
  if(e.target&&e.target.id==='tabs')edges(e.target);
  if(e.target&&e.target.id==='ctl')edges(e.target);
 },true);
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',refresh);
 else refresh();
 setTimeout(refresh,300);setTimeout(refresh,1200);
})();
