let csrf='';
const $=s=>document.querySelector(s);
const esc=s=>String(s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
async function me(){const r=await fetch('/api/me');const j=await r.json();csrf=j.csrf||'';$('#login').hidden=j.auth;$('#panel').hidden=!j.auth;$('#who').textContent=j.auth?('Администратор: '+j.user):'';if(j.auth)load();}
async function load(){const r=await fetch('/api/recipes');const j=await r.json();$('#rows').innerHTML=(j.items||[]).map(x=>'<tr><td>'+x.id+'</td><td>'+esc(x.name)+'</td><td>'+esc(x.tone)+'</td><td>'+esc(x.fix)+'</td><td><button class="btn ghost" data-del="'+x.id+'">×</button></td></tr>').join('');}
$('#lf').onsubmit=async e=>{e.preventDefault();const r=await fetch('/api/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:$('#u').value,pass:$('#p').value})});if(r.ok)me();else $('#err').textContent='Неверный вход';};
$('#out').onclick=async()=>{await fetch('/api/logout',{method:'POST'});me();};
$('#rf').onsubmit=async e=>{e.preventDefault();await fetch('/api/recipes',{method:'POST',headers:{'Content-Type':'application/json','X-CSRF':csrf},body:JSON.stringify({name:$('#n').value,tone:$('#t').value,fix:$('#f').value})});$('#n').value='';load();};
$('#rows').onclick=async e=>{const id=e.target.dataset.del;if(!id)return;await fetch('/api/recipes?id='+id,{method:'DELETE',headers:{'X-CSRF':csrf}});load();};
me();
