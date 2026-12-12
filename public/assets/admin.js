let csrf='';
const $=s=>document.querySelector(s);
const esc=s=>String(s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
async function me(){
 try{const r=await fetch('/api/me');const j=await r.json();csrf=j.csrf||'';
  $('#login').hidden=!!j.auth;$('#panel').hidden=!j.auth;$('#who').textContent=j.auth?('Администратор: '+j.user):'';
  if(j.auth)await load();
 }catch{$('#err').textContent='Сервер недоступен';}
}
async function load(){
 try{const r=await fetch('/api/recipes');const j=await r.json();
  $('#rows').innerHTML=(j.items||[]).map(x=>'<tr><td>'+esc(x.id)+'</td><td>'+esc(x.name)+'</td><td>'+esc(x.tone)+'</td><td>'+esc(x.fix)+'</td><td><button class="btn ghost" data-del="'+esc(x.id)+'">×</button></td></tr>').join('')||'<tr><td colspan="5">Реестр пуст</td></tr>';
 }catch{$('#rows').innerHTML='<tr><td colspan="5">Ошибка загрузки</td></tr>';}
}
$('#lf').onsubmit=async e=>{e.preventDefault();$('#err').textContent='';
 try{const r=await fetch('/api/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:$('#u').value,pass:$('#p').value})});
  if(r.ok){$('#p').value='';me();}else $('#err').textContent=r.status===429?'Слишком много попыток, подождите минуту':'Неверный логин или пароль';
 }catch{$('#err').textContent='Ошибка сети';}};
$('#out').onclick=async()=>{await fetch('/api/logout',{method:'POST'});me();};
$('#rf').onsubmit=async e=>{e.preventDefault();
 await fetch('/api/recipes',{method:'POST',headers:{'Content-Type':'application/json','X-CSRF':csrf},body:JSON.stringify({name:$('#n').value,tone:$('#t').value,fix:$('#f').value})});
 $('#n').value='';$('#t').value='';$('#f').value='';load();};
$('#rows').onclick=async e=>{const id=e.target.dataset.del;if(!id)return;await fetch('/api/recipes?id='+encodeURIComponent(id),{method:'DELETE',headers:{'X-CSRF':csrf}});load();};
me();
