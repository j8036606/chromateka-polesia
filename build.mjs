import fs from 'node:fs/promises';
import {SITE,NAV,MACHINES,CTRL,TONES,RULES,P6,P10,P12DELTA,DEFECTS,QC,CHEMS,GLOSSARY,ARTICLES} from './src/content.mjs';
const OUT='public';
const esc=s=>String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
const LOGO='<svg viewBox="0 0 64 64" aria-hidden="true"><circle cx="32" cy="32" r="29" fill="none" stroke="currentColor" stroke-width="3"/><path d="M23 46 L41 46 L37 20 L27 20 Z" fill="currentColor"/><path d="M25.6 26 h12.8 M24.9 32 h14.2 M24.2 38 h15.6 M23.5 44 h17" stroke="#10163f" stroke-width="1.7"/><path d="M37 20 C45 18 49 25 46 31" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round"/></svg>';
const table=(head,rows,wide=true)=>'<div class="tablewrap"><table'+(wide?' class="wide"':'')+'><thead><tr>'+head.map(h=>'<th>'+esc(h)+'</th>').join('')+'</tr></thead><tbody>'+rows.map(r=>'<tr>'+r.map(c=>'<td>'+esc(c)+'</td>').join('')+'</tr>').join('')+'</tbody></table></div><p class="scrollhint">↔ таблицу можно прокручивать по горизонтали</p>';
const steps=arr=>'<div class="tablewrap"><table class="wide"><thead><tr><th>№</th><th>Главная функция</th><th>Параметры</th><th>Параллельные / примечание</th></tr></thead><tbody>'+arr.map(l=>{const[n,m,p,q]=l.split('|');return '<tr><td>'+n+'</td><td>'+esc(m)+'</td><td>'+esc(p)+'</td><td>'+esc(q)+'</td></tr>';}).join('')+'</tbody></table></div>';
function page(o){
 const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h===o.path?' aria-current="page"':'')+'>'+t+'</a>').join('');
 const scripts=(o.js||[]).map(s=>'<script src="/assets/'+s+'"></script>').join('');
 return '<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#141a4d">'
 +'<title>'+esc(o.title)+'</title><meta name="description" content="'+esc(o.desc)+'">'
 +'<link rel="canonical" href="'+SITE.url+o.path+'"><link rel="manifest" href="/manifest.webmanifest"><link rel="icon" href="/assets/icon.svg">'
 +'<meta property="og:title" content="'+esc(o.title)+'"><meta property="og:description" content="'+esc(o.desc)+'"><meta property="og:type" content="website"><meta property="og:url" content="'+SITE.url+o.path+'"><meta property="og:image" content="'+SITE.url+'/assets/icon.svg">'
 +'<link rel="stylesheet" href="/assets/app.css">'
 +'<script type="application/ld+json">'+JSON.stringify(o.ld||{"@context":"https://schema.org","@type":"Organization",name:SITE.org,email:SITE.email,address:{"@type":"PostalAddress",addressLocality:"Пинск",addressRegion:"Брестская область",addressCountry:"BY"}})+'</script>'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand">'+LOGO+'<span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span><nav>'+nav+'</nav></header>'
 +'<main id="main">'+o.body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+' · <a href="mailto:'+SITE.email+'">'+SITE.email+'</a></p><p>Хроматека Полесья · цифровая химическая лаборатория · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script>'+scripts+'<script src="/assets/agent.js"></script></body></html>';
}
const cards=a=>'<div class="grid">'+a.map(c=>'<article class="card"><h3>'+esc(c[0])+'</h3><p>'+esc(c[1])+'</p>'+(c[2]?'<p class="cta"><a href="'+c[2]+'">Открыть →</a></p>':'')+'</article>').join('')+'</div>';
const P=[];
P.push(['/',page({path:'/',title:'Хроматека Полесья — лаборатория крашения ОАО «Полесье», Пинск',desc:'Рецептуры и программы крашения, паспорт оборудования Thies / Bellini / OBEM / STALAM, методики, калькулятор доз, статьи и ИИ-агент технолога.',
 body:'<div class="hero"><span class="kicker">'+SITE.org+' · Пинск · Брестская область</span><h1>Хроматека Полесья — цвет под контролем</h1><p class="lead">Единая цифровая среда химической лаборатории: рецептуры и пошаговые программы крашения, паспорт оборудования, методики контроля, расчёт доз и ИИ-агент технолога.</p><p class="cta"><a class="btn" href="/programs">Программы крашения</a> <a class="btn ghost" href="/calc">Калькулятор доз</a></p></div>'
 +'<div class="stats"><div><b>4</b><span>аппарата в паспорте</span></div><div><b>3</b><span>пошаговые программы</span></div><div><b>7</b><span>профессиональных статей</span></div><div><b>10</b><span>типовых дефектов с решением</span></div></div>'
 +'<h2>Разделы</h2>'+cards([["Оборудование","Thies eco-bloc 1350 (T858), TRD (Setex 737 XL), Bellini Leonardo / OBEM, STALAM.","/machines"],["Рецептуры","Тоны светлый / средний / тёмный / чёрный: дозы, фиксация, мыловка.","/recipes"],["Программы","Полные пошаговые листы пр. 6, пр. 10 и отличия пр. 12.","/programs"],["Лаборатория","Методики, ISO-контроль, химикаты, охрана труда.","/lab"],["Статьи","Химия фиксации, дефекты, расчёты, качество, вода, энергия, контроллеры.","/articles"],["Калькулятор","Навески красителя и химикатов, модуль ванны.","/calc"],["Словарь","18 терминов крашения и колористики.","/glossary"],["ИИ-агент","Кнопка ✦ внизу справа: ответы по базе знаний технолога.",null]])
 +'<h2>Правила цеха</h2><ul class="rules">'+RULES.map(r=>'<li>'+esc(r)+'</li>').join('')+'</ul>'})]);
P.push(['/machines',page({path:'/machines',title:'Оборудование — Хроматека Полесья',desc:'Паспорт красильного парка: Thies eco-bloc 1350 (T858), Thies TRD (Setex 737 XL), Loris Bellini Leonardo / OBEM Biella, сушилка STALAM.',
 body:'<span class="kicker">Паспорт парка</span><h1>Красильное оборудование</h1>'
 +MACHINES.map(m=>'<article class="machine"><h2>'+esc(m.n)+'</h2><p class="meta">'+esc(m.t)+'</p><div class="tablewrap"><table><tbody><tr><th>Контроллер</th><td>'+esc(m.c)+'</td></tr><tr><th>Параметры</th><td>'+esc(m.p)+'</td></tr><tr><th>Назначение</th><td>'+esc(m.u)+'</td></tr></tbody></table></div><p>'+esc(m.d)+'</p></article>').join('')
 +'<h2>Сравнение контроллеров</h2>'+table(CTRL[0],CTRL.slice(1))
 +'<p class="note">T737 XL и T858 — контроллеры (Setex / SEDO), а не самостоятельные аппараты. Leonardo — процесс-контроллер и host-ПО Loris Bellini. OBEM SpA (Via alla Brignana 21, Biella) значится изготовителем/поставщиком на шильдике; APP/ITEM API/CA/1750/1500 — инвентарный код.</p>'})]);
P.push(['/recipes',page({path:'/recipes',title:'Рецептуры крашения — Хроматека Полесья',desc:'Рецептуры хлопка активными красителями: дозы по тонам, фиксация, мыловка, правила ввода химикатов и живой реестр лаборатории.',js:['recipes.js'],
 body:'<span class="kicker">База рецептур</span><h1>Рецептуры крашения</h1>'+table(TONES[0],TONES.slice(1))
 +'<h2>Обязательные правила</h2><ul class="rules">'+RULES.map(r=>'<li>'+esc(r)+'</li>').join('')+'</ul>'
 +'<h2>Живой реестр лаборатории</h2><p>Записи ведются в <a href="/admin">админ-панели</a>.</p><div class="tablewrap"><table class="wide"><thead><tr><th>ID</th><th>Название</th><th>Тон</th><th>Фиксация</th></tr></thead><tbody id="pubrows"><tr><td colspan="4">Загрузка…</td></tr></tbody></table></div>'
 +'<p class="cta"><a class="btn" href="/programs">Пошаговые программы</a> <a class="btn ghost" href="/calc">Рассчитать навески</a></p>'})]);
P.push(['/programs',page({path:'/programs',title:'Программы крашения 6 / 10 / 12 — Хроматека Полесья',desc:'Полные пошаговые листы программ для Thies T858: светлый тон (пр. 6), средний (пр. 10) и отличия тёмного (пр. 12).',
 body:'<span class="kicker">Для операторов T858</span><h1>Пошаговые программы</h1><p class="lead">Исправленные редакции: линейное дозирование, свежая вода под щёлочь, полные сливы, мыловка при 98 °C, заданные выдержки.</p>'
 +'<nav class="toc"><a href="#p6">Пр. 6 — светлый</a><a href="#p10">Пр. 10 — средний</a><a href="#p12">Пр. 12 — тёмный</a></nav>'
 +'<h2 id="p6">Программа 6 · светлый тон · 38 шагов</h2><p class="meta">Циркуляция I→4 / I←6 мин, насос 75 % (СТОП на сливах). Итого ≈ 4 ч 00–4 ч 20.</p>'+steps(P6)
 +'<h2 id="p10">Программа 10 · средний тон · 46 шагов</h2><p class="meta">Сода + каустик. Итого ≈ 5 ч 40–6 ч 10. pH контролируется вручную: фиксация 11–13, нейтрализация 6,5–7,0.</p>'+steps(P10)
 +'<h2 id="p12">Программа 12 · тёмный тон · отличия от пр. 10</h2>'+table(P12DELTA[0],P12DELTA.slice(1),false)
 +'<p class="note">Дозы красителя, соли, соды и каустика задаются рецептурной картой тона и в пошаговый лист не входят. Перед вводом сверьте имена функций и лимиты с конфигурацией вашего T858.</p>'})]);
P.push(['/lab',page({path:'/lab',title:'Лаборатория: методики, контроль, химикаты — Хроматека Полесья',desc:'Методики контроля крашения, стандарты ISO устойчивости, справочник химикатов и требования охраны труда.',
 body:'<span class="kicker">Методики и контроль</span><h1>Химическая лаборатория</h1>'
 +'<h2>Контроль качества</h2>'+table(QC[0],QC.slice(1))
 +'<h2>Справочник химикатов</h2>'+table(CHEMS[0],CHEMS.slice(1))
 +'<h2>Порядок испытаний партии</h2><ol class="rules"><li>Отбор пробы после сушки, кондиционирование 24 ч.</li><li>Измерение тона (спектрофотометр, D65/10°), расчёт ΔE2000 к эталону.</li><li>pH водной вытяжки по ISO 3071.</li><li>Устойчивость к стирке ISO 105-C06 и к трению ISO 105-X12.</li><li>Запись результата в журнал и решение: годно / доработка / перекрас.</li></ol>'
 +'<h2>Охрана труда</h2><ul class="rules"><li>Каустик и концентрированная уксусная кислота: щиток, перчатки, фартук; работа при вентиляции.</li><li>Щёлочь в глаза — немедленно промывать водой 15 минут и обратиться за медпомощью.</li><li>Запрещено смешивать кислоту и щёлочь вне аппарата: бурная экзотермическая реакция.</li><li>Горячие ванны 98 °C и пар: не открывать аппарат до сброса давления и охлаждения.</li></ul>'})]);
P.push(['/articles',page({path:'/articles',title:'Статьи технолога-колориста — Хроматека Полесья',desc:'Профессиональные материалы: химия активных красителей, дефекты, расчёты, ISO-контроль, вода и стоки, энергия, контроллеры.',
 body:'<span class="kicker">База знаний</span><h1>Статьи и методики</h1><div class="grid">'+ARTICLES.map(a=>'<article class="card"><h3><a href="/article-'+a.slug+'">'+esc(a.title)+'</a></h3><p>'+esc(a.desc)+'</p><p class="cta"><a href="/article-'+a.slug+'">Читать →</a></p></article>').join('')+'</div>'})]);
for(const a of ARTICLES){
 const body='<span class="kicker">Статья</span><h1>'+esc(a.title)+'</h1><p class="lead">'+esc(a.lead)+'</p>'
  +'<nav class="toc">'+a.s.map((s,i)=>'<a href="#s'+i+'">'+esc(s.h)+'</a>').join('')+'</nav>'
  +a.s.map((s,i)=>'<section><h2 id="s'+i+'">'+esc(s.h)+'</h2>'+(s.p||[]).map(p=>'<p>'+esc(p)+'</p>').join('')+(s.ul?'<ul class="rules">'+s.ul.map(x=>'<li>'+esc(x)+'</li>').join('')+'</ul>':'')+(s.t?table(s.t.head,s.t.rows):'')+(s.note?'<p class="note">'+esc(s.note)+'</p>':'')+'</section>').join('')
  +'<p class="cta"><a class="btn ghost" href="/articles">← Все статьи</a></p>';
 P.push(['/article-'+a.slug,page({path:'/article-'+a.slug,title:a.title+' — Хроматека Полесья',desc:a.desc,body,ld:{"@context":"https://schema.org","@type":"Article",headline:a.title,description:a.desc,author:{"@type":"Organization",name:SITE.org},publisher:{"@type":"Organization",name:SITE.org}}})]);
}
P.push(['/calc',page({path:'/calc',title:'Калькулятор доз крашения — Хроматека Полесья',desc:'Расчёт навесок красителя и химикатов, модуля ванны и фактических концентраций для аппарата Thies eco-bloc 1350.',js:['calc.js'],
 body:'<span class="kicker">Инженерный инструмент</span><h1>Калькулятор доз</h1><p class="lead">Краситель считается от массы волокна (owf), химикаты — от объёма ванны (г/л).</p>'
 +'<form id="calc" class="calcform"><div class="grid2"><label>Загрузка пряжи, кг<input id="load" type="number" value="200" min="1" step="1"></label><label>Объём ванны, л<input id="vol" type="number" value="1600" min="1" step="10"></label><label>Краситель, % owf<input id="dye" type="number" value="2" min="0" step="0.1"></label><label>Соль NaCl, г/л<input id="salt" type="number" value="40" min="0" step="1"></label><label>Сода кальц., г/л<input id="soda" type="number" value="12" min="0" step="0.5"></label><label>Каустик 100 %, г/л<input id="caustic" type="number" value="1.5" min="0" step="0.1"></label><label>Уксус 80 %, г/л<input id="acid" type="number" value="1" min="0" step="0.1"></label><label>Мыловочный агент, г/л<input id="soap" type="number" value="2" min="0" step="0.1"></label></div><p class="cta"><button class="btn" type="submit">Рассчитать</button> <button class="btn ghost" type="reset">Сброс</button></p></form>'
 +'<h2>Результат</h2><div class="tablewrap"><table><tbody id="calcout"><tr><td>Введите данные и нажмите «Рассчитать»</td></tr></tbody></table></div>'
 +'<p class="note">Каустик дан в пересчёте на 100 %: для 50 %-ного раствора навеску удвоить. Глауберова соль — дозу ×2 относительно NaCl. Значения ориентировочные, сверяйте с картой красителя.</p>'})]);
P.push(['/glossary',page({path:'/glossary',title:'Словарь терминов крашения — Хроматека Полесья',desc:'Термины колористики и крашения: owf, модуль ванны, выборка, фиксация, гидролиз, ΔE, метамерия, реверс.',
 body:'<span class="kicker">Справочник</span><h1>Словарь терминов</h1>'+table(["Термин","Определение"],GLOSSARY,false)})]);
P.push(['/admin',page({path:'/admin',title:'Админ-панель — Хроматека Полесья',desc:'Управление реестром рецептур лаборатории.',js:['admin.js'],
 body:'<span class="kicker">Служебный раздел</span><h1>Админ-панель лаборатории</h1>'
 +'<section id="login" class="panelbox"><form id="lf"><label>Логин<input id="u" autocomplete="username"></label><label>Пароль<input id="p" type="password" autocomplete="current-password"></label><p class="cta"><button class="btn">Войти</button></p><p id="err" class="err"></p></form></section>'
 +'<section id="panel" hidden><p id="who" class="meta"></p><p class="cta"><button class="btn ghost" id="out">Выйти</button></p><form id="rf" class="panelbox"><label>Название<input id="n" required></label><label>Тон<input id="t" required></label><label>Фиксация<input id="f" required></label><p class="cta"><button class="btn">Добавить рецептуру</button></p></form><div class="tablewrap"><table class="wide"><thead><tr><th>ID</th><th>Название</th><th>Тон</th><th>Фиксация</th><th></th></tr></thead><tbody id="rows"></tbody></table></div></section>'})]);
await fs.mkdir(OUT,{recursive:true});
for(const [p,html] of P){
 const file=OUT+(p==='/'?'/index.html':p+'.html');
 await fs.writeFile(file,html,'utf8');
}
await fs.writeFile(OUT+'/sitemap.xml','<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'+P.filter(([p])=>p!=='/admin').map(([p])=>'<url><loc>'+SITE.url+p+'</loc><changefreq>weekly</changefreq></url>').join('\n')+'\n</urlset>','utf8');
await fs.writeFile(OUT+'/robots.txt','User-agent: *\nAllow: /\nDisallow: /admin\nDisallow: /api/\nSitemap: '+SITE.url+'/sitemap.xml\n','utf8');
console.log('Собрано страниц: '+P.length);
