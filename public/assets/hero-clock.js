/* Часы пульта: расчётное время окончания варки (fix-all.sh) */
(function(){
var root=document.getElementById("console");if(!root)return;
var stage=document.getElementById("cxstage");if(!stage)return;
var writing=false;
function minutes(){
 var cells=stage.querySelectorAll(".cx-cell");
 for(var i=0;i<cells.length;i++){
  if(cells[i].hasAttribute("data-end"))continue;
  var s=cells[i].querySelector("span"),b=cells[i].querySelector("b");
  if(!s||!b||s.textContent.indexOf("Длительность")<0)continue;
  var t=b.textContent,m=t.match(/(\d+)\s*ч\s*(\d+)/);
  if(m)return (+m[1])*60+(+m[2]);
  var m2=t.match(/(\d+)\s*мин/);if(m2)return +m2[1];
 }
 return null;
}
function pad(n){return String(n).padStart(2,"0");}
function ending(min){
 var now=new Date(),end=new Date(now.getTime()+min*60000);
 var hm=pad(end.getHours())+":"+pad(end.getMinutes());
 var same=end.toDateString()===now.toDateString();
 return {text:same?hm:hm+" · "+pad(end.getDate())+"."+pad(end.getMonth()+1),
  full:"Выгрузка ≈ "+pad(end.getDate())+"."+pad(end.getMonth()+1)+"."+end.getFullYear()+" "+hm};
}
function refresh(){
 if(writing)return;
 var min=minutes();if(min==null)return;
 var e=ending(min),el=stage.querySelector(".cx-cell[data-end]");
 if(el){var b=el.querySelector("b");
  if(b&&b.textContent!==e.text){writing=true;b.textContent=e.text;el.title=e.full;writing=false;}
  return;}
 var out=stage.querySelector(".cx-out");if(!out)return;
 writing=true;
 el=document.createElement("div");el.className="cx-cell";el.setAttribute("data-end","1");el.title=e.full;
 var sp=document.createElement("span");sp.textContent="Окончание";
 var bb=document.createElement("b");bb.textContent=e.text;
 var ii=document.createElement("i");ii.textContent="выгрузка от текущего времени";
 el.appendChild(sp);el.appendChild(bb);el.appendChild(ii);
 var first=out.querySelector(".cx-cell");
 out.insertBefore(el,first?first.nextSibling:null);
 writing=false;
}
new MutationObserver(function(){refresh();}).observe(stage,{childList:true,subtree:true});
setInterval(function(){
 var min=minutes();if(min==null)return;
 var el=stage.querySelector(".cx-cell[data-end]");if(!el)return;
 var e=ending(min),b=el.querySelector("b");
 if(b&&b.textContent!==e.text){writing=true;b.textContent=e.text;el.title=e.full;writing=false;}
},20000);
refresh();
})();
