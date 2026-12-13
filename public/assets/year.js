/* Хроматека Полесья — автоматический год в подвале.
   Работает на всех страницах, включая динамически перерисованные подвалы. */
(function(){
 var Y=String(new Date().getFullYear());
 var FOOT='footer,.site-foot,.foot,#footer';
 var pend=false;
 function fill(){
  document.querySelectorAll('[data-year]').forEach(function(el){
   if(el.textContent!==Y)el.textContent=Y;
  });
  document.querySelectorAll(FOOT).forEach(function(f){
   var w=document.createTreeWalker(f,NodeFilter.SHOW_TEXT,null),n,edits=[];
   while((n=w.nextNode())){
    if(n.parentElement&&n.parentElement.hasAttribute('data-year'))continue;
    if(/\b20\d{2}\b/.test(n.nodeValue))edits.push(n);
   }
   edits.forEach(function(t){
    var next=t.nodeValue.replace(/\b20\d{2}\b/g,Y);
    if(next!==t.nodeValue)t.nodeValue=next;
   });
   if(f.textContent.indexOf('\u00A9')>-1&&!f.querySelector('[data-year]')){
    var span=document.createElement('span');span.setAttribute('data-year','');span.textContent=Y;
    var tw=document.createTreeWalker(f,NodeFilter.SHOW_TEXT,null),t2;
    while((t2=tw.nextNode())){
     var i=t2.nodeValue.indexOf('\u00A9');
     if(i>-1){
      var after=t2.splitText(i+1);
      after.parentNode.insertBefore(span,after);
      break;
     }
    }
   }
  });
 }
 function schedule(){if(pend)return;pend=true;requestAnimationFrame(function(){pend=false;fill();});}
 fill();
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',fill);
 addEventListener('pageshow',schedule);
 if('MutationObserver' in window){
  new MutationObserver(function(ms){
   for(var i=0;i<ms.length;i++){
    var m=ms[i];
    if(m.type==='childList'&&m.addedNodes.length){schedule();return;}
   }
  }).observe(document.documentElement,{childList:true,subtree:true});
 }
})();
