const box=document.createElement('div');box.id='agent';
box.innerHTML='<div class="panel"><div class="log" id="alog"></div><form id="aform"><input id="ain" placeholder="Спросите технолога…" autocomplete="off"><button class="btn" type="submit">→</button></form></div><button class="fab" id="afab" title="ИИ-агент лаборатории">✦</button>';
document.body.appendChild(box);
const log=box.querySelector('#alog');
const add=(t,c)=>{const d=document.createElement('div');d.className='msg '+c;d.textContent=t;log.appendChild(d);log.scrollTop=log.scrollHeight;};
box.querySelector('#afab').onclick=()=>box.classList.toggle('open');
box.querySelector('#aform').onsubmit=async e=>{e.preventDefault();const i=box.querySelector('#ain');const q=i.value.trim();if(!q)return;i.value='';add(q,'u');add('…','a');
 try{const r=await fetch('/api/agent',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({q})});const j=await r.json();log.lastChild.textContent=j.answer||j.error||'нет ответа';}
 catch{log.lastChild.textContent='Ошибка сети';}};
