fetch('/api/recipes').then(r=>r.json()).then(j=>{
 const t=document.getElementById('pubrows');if(!t)return;
 t.innerHTML=(j.items||[]).map(x=>'<tr><td>'+x.id+'</td><td>'+x.name+'</td><td>'+x.tone+'</td><td>'+x.fix+'</td></tr>').join('');
}).catch(()=>{});
