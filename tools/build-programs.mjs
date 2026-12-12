import fs from 'node:fs/promises';
import {SITE,NAV,RULES,P12DELTA} from '../src/content.mjs';
import {P6,P10,P12,P9,norm,CHEM} from '../public/assets/pdata.js';
import {profileSVG} from '../public/assets/charts.js';
const esc=s=>String(s??'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');

const LABEL={wetting:'смачиватель + пеногаситель',acid:'уксусная кислота',salt:'соль',dye:'краситель',soda:'сода кальцинированная',caustic:'сода каустическая',soap:'мыловочный агент',softener:'мягчитель',rinse:'чистая вода'};
function rows(p){
 return norm(p).map(s=>{
  let fn='',par='',note=[];
  if(s.fn==='start'){fn='Старт программы';par='системная функция, автоподтверждение';note.push('Наполнение к этому шагу не привязывать');}
  else if(s.fn==='end'){fn='Конец программы';par='системная функция';}
  else if(s.fn==='call'){fn='Химикаты / вызов оператора';par=(LABEL[s.chem]||CHEM[s.chem]||s.chem)+' → '+s.target;
   const b=p.bdd&&p.bdd[s.n];
   if(b)note.push('БдД1: '+(b[3]==='fresh'?'свежая вода':'красильная ванна')+' '+b[0]+' °C, '+b[1]+' см, '+b[2]+' мин');
   else note.push('После ввода отжать кнопку вызова');}
  else if(s.fn==='transfer'){fn='ПБ → машина';par=s.temp+' °C, уровень '+s.level+' см, '+s.min+' мин';}
  else if(s.fn==='temp'){fn='Регулятор температур';par=s.temp+' °C · градиент '+s.grad+' °C/мин · выдержка '+(s.hold===null?'—':s.hold+' мин');
   note.push(s.label);
   if(s.n===4)note.push('Насос 75 %, циркуляция 4/6 — копируемые функции');
   const b=p.pb&&p.pb[s.n];
   if(b)note.push('ПБ: '+b[0]+' °C, '+b[1]+' см, '+b[2]+' мин ('+(LABEL[b[3]]||b[3])+')');}
  else if(s.fn==='dose'){fn='Дозирование '+s.tank;par='ЛИНЕЙНО '+s.min+' мин · '+s.temp+' °C · градиент 0 · промывка вода 2';
   note.push(s.medium==='fresh'?'Раствор на свежей воде':'Раствор в красильной ванне');}
  else{fn=s.mode==='full'?'Слив ПОЛНЫЙ':'Слив уровень';par=s.min+' мин'+(s.mode==='full'?' · до пустого аппарата':' · освобождение объёма');
   note.push(s.pump==='stop'?'Насос СТОП':'Насос работает');}
  return{n:String(s.n).padStart(3,'0'),fn,par,note:note.filter(Boolean).join('; ')||'—'};});}
function estimate(p){
 let t=20,min=0;
 norm(p).forEach(s=>{
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3;min+=Math.abs(s.temp-t)/g+(s.hold||0);t=s.temp;}
  else if(s.fn==='dose')min+=s.min;
  else if(s.fn==='drain')min+=s.min;
  else if(s.fn==='transfer'){min+=s.min;t=s.temp;}
  else if(s.fn==='call')min+=2;});
 const h=Math.floor(min/60),m=Math.round(min%60);
 return h+' ч '+String(m).padStart(2,'0')+' мин';}
const PROG=[
 {p:P6,id:'p6',chip:'Пр. 6 — светлый',title:'Программа 6 · светлый тон',tone:'≤1 % красителя',cls:'t-light',
  meta:'Сода кальцинированная, фиксация 20 мин, одна нейтрализация, мыловка 98 °C 15 мин.'},
 {p:P10,id:'p10',chip:'Пр. 10 — средний',title:'Программа 10 · средний тон',tone:'1–3 % красителя',cls:'t-medium',
  meta:'Сода + каустик, фиксация 40 мин, две нейтрализации, горячая промывка 85 °C.'},
 {p:P12,id:'p12',chip:'Пр. 12 — тёмный',title:'Программа 12 · тёмный тон',tone:'3–6 % красителя',cls:'t-dark',
  meta:'Сода 20 мин + каустик 30 мин, фиксация 60 мин, мыловка 20 мин, горячая промывка 90 °C.'},
 {p:P9,id:'p9',chip:'Пр. 9 — >6 % и бирюза',title:'Программа 9 · тёмный тон >6 % и бирюза',tone:'6–10 % красителя',cls:'t-black',
  meta:'Дозирование красителя 40 мин, миграция 20 мин, фиксация 70 мин, ДВЕ мыловки 98 °C по 20 мин, мягчитель в свежей воде.',
  audit:true}
];
const table=p=>{
 const r=rows(p);
 return '<div class="tablewrap"><table class="wide steps-t"><caption>'+esc(p.name)+' · '+r.length+' шагов · расчётное время ≈ '+estimate(p)+'</caption>'
 +'<thead><tr><th scope="col">№</th><th scope="col">Главная функция</th><th scope="col">Параметры</th><th scope="col">Параллельные функции / примечание</th></tr></thead><tbody>'
 +r.map(x=>'<tr data-step="'+esc(x.n)+'"><td>'+esc(x.n)+'</td><td>'+esc(x.fn)+'</td><td>'+esc(x.par)+'</td><td>'+esc(x.note)+'</td></tr>').join('')
 +'</tbody></table></div><p class="scrollhint">↔ таблицу можно прокручивать по горизонтали; колонка № закреплена</p>';};
const delta='<h3>Отличия пр. 12 от пр. 10</h3><div class="tablewrap"><table><thead><tr><th scope="col">Параметр</th><th scope="col">пр. 10 (средний)</th><th scope="col">пр. 12 (тёмный)</th></tr></thead><tbody>'
 +P12DELTA.slice(1).map(r=>'<tr><td>'+esc(r[0])+'</td><td>'+esc(r[1])+'</td><td>'+esc(r[2])+'</td></tr>').join('')+'</tbody></table></div>';
const totalSteps=PROG.reduce((s,x)=>s+x.p.steps.length,0);
const body='<span class="kicker">Для операторов T858</span><h1>Пошаговые программы</h1>'
 +'<p class="lead">Все четыре действующие программы крашения хлопка на аппарате «Эко-блок 1350» в одном месте: светлый, средний, тёмный и глубокий тон с бирюзой. Исправленные редакции — линейное дозирование, свежая вода под щёлочь, полные сливы, мыловка при 98 °C, заданные выдержки.</p>'
 +'<div class="stats"><div><b>4</b><span>программы</span></div><div><b>'+totalSteps+'</b><span>шагов суммарно</span></div><div><b>52</b><span>шага в пр. 9</span></div><div><b>25</b><span>правил валидатора</span></div></div>'
 +'<div class="prog-tools panelbox"><label for="psearch">Поиск по шагам всех программ</label>'
 +'<input id="psearch" type="search" placeholder="например: дозирование, 98, мягчитель, слив полный" autocomplete="off">'
 +'<div class="row tight"><button class="btn sm ghost" id="pexpand" type="button">Развернуть все</button><button class="btn sm ghost" id="pcollapse" type="button">Свернуть все</button><button class="btn sm ghost" id="pprint" type="button">Печать</button><span class="muted" id="pfound"></span></div></div>'
 +'<nav class="toc" aria-label="Программы">'+PROG.map(x=>'<a href="#'+x.id+'" data-chip="'+x.id+'">'+esc(x.chip)+'</a>').join('')+'<a href="/program9">Аудит пр. 9 →</a></nav>'
 +PROG.map(x=>'<section class="prog-sec" id="'+x.id+'" data-sec="'+x.id+'">'
  +'<div class="prog-head"><h2>'+esc(x.title)+' <span class="tone '+x.cls+'">'+esc(x.tone)+'</span></h2>'
  +'<button class="btn sm ghost prog-toggle" type="button" data-toggle="'+x.id+'" aria-expanded="true" aria-controls="body-'+x.id+'">Свернуть</button></div>'
  +'<div class="prog-body" id="body-'+x.id+'">'
  +'<p class="meta">Циркуляция I→4 / I←6 мин, насос 75 % (копируемые с шага 004, СТОП на сливах). '+esc(x.meta)+' Расчётное время ≈ '+estimate(x.p)+'. <span class="pcount" data-count="'+x.id+'"></span></p>'
  +'<div class="prog-note">'+profileSVG(x.p)+'</div>'
  +(x.audit?'<div class="hintbox">Исходный лист пр. 9 содержал 18 замечаний, из них 12 критичных: градиенты в дозировании, щёлочь и мягчитель в красильной ванне, частичные сливы, дубль нейтрализации, отсутствующие выдержки. <a href="/program9">Полный разбор ошибок →</a></div>':'')
  +table(x.p)
  +(x.id==='p12'?delta:'')
  +(x.id==='p9'?'<div class="hintbox"><b>Бирюза:</b> фталоцианиновые красители требуют секвестранта, дозирования 30–40 мин и миграции 20–30 мин. Мягчитель — катионный, вводится последним при 40 °C и pH 5–6 только после полного слива и нейтрализации.</div>':'')
  +'</div></section>').join('')
 +'<h2>Общие правила для всех программ</h2><ul class="rules">'+RULES.map(r=>'<li>'+esc(r)+'</li>').join('')+'</ul>'
 +'<p class="note">Дозы красителя, соли, соды и каустика задаются рецептурной картой тона и в пошаговый лист не входят. Перед вводом сверьте имена функций и лимиты параметров с конфигурацией вашего T858. Проверить программу на ошибки можно в <a href="/studio">Студии технолога</a> → вкладка «Валидатор».</p>'
 +'<p class="cta"><a class="btn" href="/studio">Открыть валидатор</a> <a class="btn ghost" href="/calc">Калькулятор доз</a></p>';
const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h==='/programs'?' aria-current="page"':'')+'>'+esc(t)+'</a>').join('');
const html='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="dark"><meta name="theme-color" content="#141a4d">'
 +'<title>Пошаговые программы 6 / 10 / 12 / 9 — Хроматека Полесья</title>'
 +'<meta name="description" content="Полные пошаговые программы крашения хлопка на Thies Эко-блок 1350 (T858): светлый тон пр. 6, средний пр. 10, тёмный пр. 12 и глубокий тон с бирюзой пр. 9. Поиск по шагам, температурные профили, правила цеха.">'
 +'<link rel="canonical" href="'+SITE.url+'/programs"><link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg"><link rel="manifest" href="/manifest.webmanifest">'
 +'<meta property="og:title" content="Пошаговые программы крашения 6 / 10 / 12 / 9"><meta property="og:description" content="Все программы T858 в одном месте с поиском по шагам"><meta property="og:type" content="article"><meta property="og:url" content="'+SITE.url+'/programs">'
 +'<link rel="stylesheet" href="/assets/app.css">'
 +'<script type="application/ld+json">'+JSON.stringify({"@context":"https://schema.org","@type":"TechArticle",headline:"Пошаговые программы крашения 6 / 10 / 12 / 9",description:"Полные пошаговые листы программ для контроллера Thies T858",author:{"@type":"Organization",name:SITE.org},publisher:{"@type":"Organization",name:SITE.org}})+'</script>'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand"><span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span><nav>'+nav+'</nav></header><main id="main">'+body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+' · <a href="mailto:'+SITE.email+'">'+SITE.email+'</a></p><p>Хроматека Полесья · пошаговые программы · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script><script src="/assets/programs.js"></script><script src="/assets/agent.js"></script></body></html>';
await fs.writeFile('public/programs.html',html,'utf8');
console.log('programs.html: '+PROG.length+' программы, '+totalSteps+' шагов (пр.9 включена)');
