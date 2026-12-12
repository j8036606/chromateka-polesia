import fs from 'node:fs/promises';
import {ARTICLES,GLOSSARY,MACHINES,DEFECTS,CHEMS,TONES,QC} from '../src/content.mjs';
import {PROGRAMS,norm,CHEM} from '../public/assets/pdata.js';
const rec=[];
const add=(kind,title,sub,url,body,keys)=>rec.push({kind,title,sub,url,body:String(body||'').slice(0,240),keys:String(keys||'').toLowerCase()});
const PAGES=[['/','Главная','Пульт крашения, метрики, разделы'],['/machines','Оборудование','Паспорт парка'],['/recipes','Рецептуры','Дозы по тонам'],['/programs','Программы','Пошаговые листы 6 / 10 / 12 / 9'],['/program9','Аудит программы 9','Разбор ошибок и бирюза'],['/lab','Лаборатория','Методики, ISO, химикаты'],['/articles','Статьи','База знаний'],['/calc','Калькулятор','Навески и модуль ванны'],['/glossary','Словарь','Термины'],['/studio','Студия технолога','Партии, брак, склад, KPI']];
PAGES.forEach(p=>add('Раздел',p[1],p[2],p[0],p[2],p[1]));
const PID={p6:'p6',p10:'p10',p12:'p12',p9:'p9'};
for(const p of PROGRAMS){
 if(!PID[p.id])continue;
 add('Программа',p.name,'полный пошаговый лист','/programs#'+PID[p.id],p.meta.volume+' л · '+p.steps.length+' шагов',p.name);
 norm(p).forEach(s=>{
  let ptxt='';
  if(s.fn==='temp')ptxt=s.temp+' °C, градиент '+s.grad+', выдержка '+(s.hold===null?'—':s.hold)+' мин, '+s.label;
  else if(s.fn==='dose')ptxt='дозирование '+s.tank+', '+s.min+' мин, '+s.temp+' °C, '+(s.medium==='fresh'?'свежая вода':'красильная ванна');
  else if(s.fn==='call')ptxt='вызов оператора: '+(CHEM[s.chem]||s.chem)+' → '+s.target;
  else if(s.fn==='transfer')ptxt='перекачка ПБ → машина, '+s.temp+' °C, '+s.level+' см';
  else if(s.fn==='drain')ptxt='слив '+(s.mode==='full'?'полный':'уровень')+', '+s.min+' мин, насос '+s.pump;
  else ptxt='системная функция';
  add('Шаг',String(s.n).padStart(3,'0')+' · '+p.name.replace('Программа ','пр. ').split(' · ')[0],ptxt,'/programs?s='+String(s.n).padStart(3,'0')+'#'+PID[p.id],ptxt,p.name+' '+s.label);
 });
}
ARTICLES.forEach(a=>add('Статья',a.title,a.desc,'/article-'+a.slug,a.lead,a.title));
GLOSSARY.forEach(g=>add('Термин',g[0],g[1],'/glossary',g[1],g[0]));
MACHINES.forEach(m=>add('Аппарат',m.n,m.t,'/machines',m.p+' · '+m.u,m.n+' '+m.c));
DEFECTS.forEach(d=>add('Дефект',d[0],d[1],'/article-defekty-krasheniya',d[2],d[0]+' '+d[1]));
CHEMS.forEach(c=>add('Химикат',c[0],c[1],'/lab','доза '+c[2]+' · '+c[3],c[0]));
TONES.slice(1).forEach(t=>add('Тон',t[0],'краситель '+t[1]+' % owf','/recipes','соль '+t[2]+' г/л · '+t[3]+' · фиксация '+t[5],t[0]));
QC.forEach(q=>add('Контроль',q[0],q[1],'/lab',q[2]+' · '+q[3],q[0]+' '+q[1]));
[['batches','Журнал партий'],['defects','Брак и перекрасы'],['stock','Склад химикатов'],['kpi','KPI right-first-time'],['cat','Каталоги'],['notes','Заметки'],['edit','Редактор программ'],['valid','Валидатор'],['grad','Калькулятор'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал проверок'],['set','Настройки']].forEach(t=>add('Студия',t[1],'вкладка студии технолога','/studio',t[1],t[1]));
await fs.writeFile('public/assets/search-index.json',JSON.stringify(rec),'utf8');
console.log('search-index.json: '+rec.length+' записей');
