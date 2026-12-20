/* Хроматека Полесья — уборка бейджа хостинга в углу экрана.
   Удаляет только сторонние элементы брендинга Netlify вне интерфейса сайта.
   Отключить для отладки: добавить ?badge=1 к адресу. */
(function(){
 if(/[?&]badge=1/.test(location.search))return;
 var SAFE='#agent,#palette,#drawer,#techsheet,main,header,footer,nav,form,table';
 var BRAND=/powered\s*by\s*netlify/i;
 var HREF=/netlify\.(com|app)/i;
 var raf=0,removed=0;
 function fixedRoot(el){
  var n=el,root=null;
  while(n&&n!==document.body&&n!==document.documentElement){
   var s;try{s=getComputedStyle(n);}catch{break;}
   if(s.position==='fixed'||s.position==='sticky')root=n;
   n=n.parentElement;
  }
  return root;
 }
 function pick(scope){
  var out=[];
  var nodes=scope.querySelectorAll('a,div,span,aside,section,iframe,button');
  for(var i=0;i<nodes.length;i++){
   var el=nodes[i];
   if(el.closest&&el.closest(SAFE))continue;
   var txt=(el.textContent||'').trim();
   var ref=el.getAttribute('href')||el.getAttribute('src')||'';
   var brand=BRAND.test(txt)||(HREF.test(ref)&&txt.length<48);
   if(!brand)continue;
   var root=fixedRoot(el)||el;
   if(root.closest&&root.closest(SAFE))continue;
   if((root.textContent||'').trim().length>90)continue;
   if(out.indexOf(root)<0)out.push(root);
  }
  return out;
 }
 function sweep(){
  var targets=pick(document);
  var all=document.querySelectorAll('*');
  for(var i=0;i<all.length;i++){
   if(all[i].shadowRoot){
    var inner=pick(all[i].shadowRoot);
    for(var j=0;j<inner.length;j++)if(targets.indexOf(inner[j])<0)targets.push(inner[j]);
   }
  }
  for(var k=0;k<targets.length;k++){
   var t=targets[k];
   if(t&&t.parentNode){t.parentNode.removeChild(t);removed++;}
  }
  if(removed)document.documentElement.classList.add('host-badge-off');
 }
 function schedule(){if(raf)return;raf=requestAnimationFrame(function(){raf=0;sweep();});}
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',schedule);
 else schedule();
 addEventListener('load',schedule);
 addEventListener('pageshow',schedule);
 if('MutationObserver' in window){
  new MutationObserver(function(ms){
   for(var i=0;i<ms.length;i++){
    var m=ms[i];
    if(m.type!=='childList'||!m.addedNodes.length)continue;
    for(var j=0;j<m.addedNodes.length;j++){
     var n=m.addedNodes[j];
     if(n.nodeType!==1)continue;
     if(n.closest&&n.closest(SAFE))continue;
     schedule();return;
    }
   }
  }).observe(document.documentElement,{childList:true,subtree:true});
 }
 setTimeout(sweep,600);setTimeout(sweep,1800);setTimeout(sweep,4000);
})();
