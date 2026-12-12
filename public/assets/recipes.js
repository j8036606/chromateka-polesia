const esc=s=>String(s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
fetch('/api/recipes').then(r=>r.json()).then(j=>{
 const t=document.getElementById('pubrows');if(!t)return;
 const items=j.items||[];
 t.innerHTML=items.length?items.map(x=>'<tr><td>'+esc(x.id)+'</td><td>'+esc(x.name)+'</td><td>'+esc(x.tone)+'</td><td>'+esc(x.fix)+'</td></tr>').join(''):'<tr><td colspan="4">Реестр пуст</td></tr>';
}).catch(()=>{const t=document.getElementById('pubrows');if(t)t.innerHTML='<tr><td colspan="4">Реестр недоступен</td></tr>';});
