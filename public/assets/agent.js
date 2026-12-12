const KEY='chroma.chat.v2';
const SUG=[
 'Чем T858 отличается от 737 XL?',
 'Сколько соли для тёмного тона?',
 'Краситель 2 % на 200 кг — сколько кг?',
 'Почему пятна после щёлочи?',
 'Что проверяет валидатор программ?',
 'Как красить бирюзу без неравномерности?'
];
const el=(t,c,x)=>{const n=document.createElement(t);if(c)n.className=c;if(x!=null)n.textContent=x;return n;};
const load=()=>{try{const v=JSON.parse(sessionStorage.getItem(KEY));return Array.isArray(v)?v.slice(-40):[]}catch{return[]}};
const store=m=>{try{sessionStorage.setItem(KEY,JSON.stringify(m.slice(-40)))}catch{}};
let msgs=load(),busy=false;
const box=el('div');box.id='agent';
const panel=el('div','panel');panel.setAttribute('role','dialog');panel.setAttribute('aria-label','ИИ-ассистент технолога');
const head=el('div','ahead');
head.appendChild(el('span','dot'));
const title=el('div');title.appendChild(el('b',null,'Ассистент Хроматеки'));
title.appendChild(el('span','sub','технолог-колорист · база знаний цеха'));
head.appendChild(title);head.appendChild(el('span','sp'));
const bClear=el('button','iact','⌫');bClear.type='button';bClear.title='Очистить диалог';bClear.setAttribute('aria-label','Очистить диалог');
const bClose=el('button','iact','✕');bClose.type='button';bClose.title='Закрыть';bClose.setAttribute('aria-label','Закрыть ассистента');
head.appendChild(bClear);head.appendChild(bClose);
const log=el('div','log');log.setAttribute('role','log');log.setAttribute('aria-live','polite');
const chips=el('div','chips');
const form=el('form');
const ta=el('textarea');ta.rows=1;ta.placeholder='Спросите про режимы, дозы, дефекты…';ta.setAttribute('aria-label','Вопрос ассистенту');
const send=el('button','send','→');send.type='submit';send.setAttribute('aria-label','Отправить вопрос');
form.appendChild(ta);form.appendChild(send);
const hint=el('div','hint','Enter — отправить, Shift+Enter — новая строка. Ответы носят справочный характер: сверяйтесь с рецептурной картой.');
panel.appendChild(head);panel.appendChild(log);panel.appendChild(chips);panel.appendChild(form);panel.appendChild(hint);
const fab=el('button','fab');fab.appendChild(el('span','fab-i','✦'));fab.appendChild(el('span','fab-t','Ассистент'));fab.type='button';fab.setAttribute('aria-expanded','false');fab.setAttribute('aria-label','Открыть ИИ-ассистента');
box.appendChild(panel);box.appendChild(fab);document.body.appendChild(box);
function safeLink(l){
 if(!l||typeof l.href!=='string')return null;
 if(!/^\/[a-z0-9\-\/]*$/.test(l.href))return null;
 const a=el('a',null,String(l.label||l.href).slice(0,60));a.href=l.href;return a;
}
function bubble(m){
 const n=el('div','msg '+(m.role==='user'?'u':'a'+(m.error?' err':'')),m.text);
 if(m.role==='assistant'){
  if(Array.isArray(m.links)&&m.links.length){
   const s=el('div','srcs');
   m.links.slice(0,4).forEach(l=>{const a=safeLink(l);if(a)s.appendChild(a);});
   if(s.childElementCount)n.appendChild(s);
  }
  if(!m.error){
   const t=el('div','mtool');
   const c=el('button','mini','Копировать');c.type='button';
   c.addEventListener('click',async()=>{try{await navigator.clipboard.writeText(m.text);c.textContent='Скопировано';setTimeout(()=>{c.textContent='Копировать'},1600);}catch{c.textContent='Не удалось';setTimeout(()=>{c.textContent='Копировать'},1600);}});
   t.appendChild(c);n.appendChild(t);
  }else{
   const t=el('div','mtool');const r=el('button','mini','Повторить');r.type='button';
   r.addEventListener('click',()=>{const last=[...msgs].reverse().find(x=>x.role==='user');if(last)ask(last.text,true);});
   t.appendChild(r);n.appendChild(t);
  }
 }
 return n;
}
function paint(){
 log.textContent='';
 if(!msgs.length){
  log.appendChild(el('div','msg a','Здравствуйте! Я ассистент химической лаборатории «Полесье». Знаю оборудование Thies / Bellini / OBEM / STALAM, рецептуры 6 / 10 / 12 / 9, дозирование, дефекты, ISO-контроль, расчёты и работу студии. Выберите подсказку или задайте вопрос.'));
  chips.textContent='';
  SUG.forEach(s=>{const b=el('button',null,s);b.type='button';b.addEventListener('click',()=>ask(s));chips.appendChild(b);});
  chips.hidden=false;
 }else{
  chips.hidden=true;
  msgs.forEach(m=>log.appendChild(bubble(m)));
 }
 log.scrollTop=log.scrollHeight;
}
function grow(){ta.style.height='auto';ta.style.height=Math.min(120,ta.scrollHeight)+'px';}
ta.addEventListener('input',grow);
ta.addEventListener('keydown',e=>{if(e.key==='Enter'&&!e.shiftKey){e.preventDefault();form.requestSubmit();}});
function open(o){
 box.classList.toggle('open',o);fab.setAttribute('aria-expanded',String(o));
 if(o){paint();setTimeout(()=>ta.focus(),60);}else fab.focus();
}
fab.addEventListener('click',()=>open(!box.classList.contains('open')));
bClose.addEventListener('click',()=>open(false));
bClear.addEventListener('click',()=>{msgs=[];store(msgs);paint();ta.focus();});
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&box.classList.contains('open'))open(false);});
async function ask(q,retry){
 q=String(q||'').trim().slice(0,500);if(!q||busy)return;
 if(retry){while(msgs.length&&msgs[msgs.length-1].role==='assistant')msgs.pop();}
 else msgs.push({role:'user',text:q});
 store(msgs);paint();
 busy=true;send.disabled=true;ta.value='';grow();
 const wait=el('div','msg a');const t=el('span','typing');t.appendChild(el('i'));t.appendChild(el('i'));t.appendChild(el('i'));
 wait.appendChild(t);log.appendChild(wait);log.scrollTop=log.scrollHeight;
 const history=msgs.slice(-7,-1).map(m=>({role:m.role,content:String(m.text).slice(0,400)}));
 try{
  const r=await fetch('/api/agent',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({q,history})});
  const j=await r.json().catch(()=>({}));
  if(!r.ok)throw new Error(j&&j.error?j.error:'Сервер вернул ошибку '+r.status);
  msgs.push({role:'assistant',text:j.answer||'Пустой ответ',links:j.links||[]});
 }catch(err){
  msgs.push({role:'assistant',text:'Не удалось получить ответ: '+(err&&err.message?err.message:'сеть недоступна')+'. Проверьте, что сервер запущен, и повторите запрос.',error:true});
 }
 store(msgs);busy=false;send.disabled=false;paint();ta.focus();
}
form.addEventListener('submit',e=>{e.preventDefault();ask(ta.value);});
paint();
