import fs from 'node:fs/promises';
import {SITE,NAV,RULES,ARTICLES,MACHINES} from '../src/content.mjs';
import {RULES as VRULES} from '../public/assets/validate.js';
const esc=s=>String(s??'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
const I={
 spool:'<path d="M8 20h8l-1.4-13h-5.2z"/><path d="M9.2 10h5.6M8.9 13h6.2M8.6 16h6.8"/><path d="M12 7c0-3 3-4 5-3"/>',
 drop:'<path d="M12 3.5c3.4 4 5.5 6.6 5.5 9.3A5.5 5.5 0 0 1 12 18.3a5.5 5.5 0 0 1-5.5-5.5C6.5 10.1 8.6 7.5 12 3.5z"/><path d="M9.4 13.2a2.7 2.7 0 0 0 2.6 2.4"/>',
 steps:'<path d="M4 6h4v4H4zM4 14h4v4H4z"/><path d="M11 7h9M11 10h6M11 15h9M11 18h6"/>',
 flask:'<path d="M10 3h4M11 3v6.2L6.4 17a2 2 0 0 0 1.7 3h7.8a2 2 0 0 0 1.7-3L13 9.2V3"/><path d="M8.2 14h7.6"/>',
 book:'<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H19v15H6.5A2.5 2.5 0 0 0 4 20.5z"/><path d="M8 7h7M8 10.5h7"/>',
 calc:'<rect x="4.5" y="3" width="15" height="18" rx="2"/><path d="M8 7h8M8 12h2M14 12h2M8 16h2M14 16h2"/>',
 terms:'<path d="M5 4h14v16l-7-3.6L5 20z"/><path d="M9 8h6M9 11.5h4"/>',
 studio:'<path d="M4 7h10M18 7h2M4 12h4M12 12h8M4 17h9M17 17h3"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="15" cy="17" r="2"/>'
};
const svg=k=>'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+I[k]+'</svg>';
const METRICS=[['Аппараты',MACHINES.length,'Thies · Bellini · STALAM','m1'],['Программы',4,'пр. 6 · 10 · 12 · 9','m2'],
 ['Шагов',182,'суммарно в листах','m3'],['Статей',ARTICLES.length,'база знаний технолога','m4'],['Правил',VRULES.length,'валидатор программ','m5']];
const TILES=[
 ['/machines','Оборудование','Паспорт парка: Thies eco-bloc 1350 (T858), TRD (Setex 737 XL), Bellini Leonardo / OBEM, сушилка STALAM.','4 аппарата','spool','t1'],
 ['/recipes','Рецептуры','Дозы по тонам, фиксация, мыловка и обязательные правила ввода химикатов.','4 тона','drop','t2'],
 ['/programs','Программы','Полные пошаговые листы пр. 6, 10, 12 и 9 с поиском по шагам и профилями.','182 шага','steps','t3'],
 ['/lab','Лаборатория','Методики, ISO-контроль устойчивости, справочник химикатов, охрана труда.','ISO · pH · ΔE','flask','t4'],
 ['/articles','Статьи','Химия фиксации, дефекты и их устранение, расчёты, качество, вода, энергия.','7 материалов','book','t5'],
 ['/calc','Калькулятор','Навески красителя и химикатов, модуль ванны, пересчёт при смене загрузки.','г/л → кг','calc','t6'],
 ['/glossary','Словарь','Термины крашения и колористики: owf, выборка, фиксация, ΔE, метамерия.','18 терминов','terms','t7'],
 ['/studio','Студия технолога','Журнал партий, брак, склад, KPI right-first-time, редактор и валидатор программ.','рабочее место','studio','t8']
];
const RANGES=[['load','Загрузка пряжи',60,400,10,'кг'],['vol','Объём ванны',800,3200,50,'л'],
 ['grad','Градиент нагрева',0.5,4,0.5,'°C/мин'],['fix','Время фиксации',10,90,5,'мин'],
 ['pump','Мощность насоса',40,100,5,'%'],['rev','Реверс I→ / I←',2,8,1,'мин'],
 ['dye','Краситель',0.1,10,0.1,'% owf'],['ftemp','Температура фиксации',40,98,2,'°C']];
const console_='<section class="console" id="console" aria-label="Пульт крашения">'
 +'<div class="console-head"><div><span class="kicker">Интерактивный пульт · Т858</span><h2>Соберите профиль крашения</h2></div>'
 +'<p class="muted">Меняйте параметры — профиль, время, расход воды и пара и подсказки пересчитываются мгновенно.</p></div>'
 +'<div class="console-body"><div class="cx-panel" role="group" aria-label="Параметры крашения">'
 +'<div class="cx-group"><span>Рецепт</span>'
 +'<div class="cx-row"><label for="c-tone">Тон</label><output id="o-tone"></output>'
 +'<select id="c-tone" data-c="tone"><option value="light">Светлый ≤1 %</option><option value="medium">Средний 1–3 %</option><option value="dark">Тёмный 3–6 %</option><option value="black">Чёрный &gt;6 %</option></select></div>'
 +RANGES.map(r=>'<div class="cx-row"><label for="c-'+r[0]+'">'+esc(r[1])+'</label><output id="o-'+r[0]+'"></output>'
  +'<input id="c-'+r[0]+'" data-c="'+r[0]+'" type="range" min="'+r[2]+'" max="'+r[3]+'" step="'+r[4]+'"></div>').join('')
 +'</div>'
 +'<div class="cx-group"><span>Отображение</span>'
 +'<label class="cx-sw"><input type="checkbox" data-c="grid" id="c-grid">сетка и шкалы</label>'
 +'<label class="cx-sw"><input type="checkbox" data-c="flow" id="c-flow">анимация циркуляции</label></div>'
 +'<div class="cx-actions"><button class="btn sm" type="button" data-a="preset">Нормы тона</button>'
 +'<button class="btn sm ghost" type="button" data-a="random">Случайно</button>'
 +'<button class="btn sm ghost" type="button" data-a="reset">Сброс</button>'
 +'<button class="btn sm ghost" type="button" data-a="svg">Скачать SVG</button></div>'
 +'</div><div class="cx-stage" id="cxstage"></div></div></section>';
const body='<div class="hero"><span class="kicker">'+esc(SITE.org)+' · Пинск · Брестская область</span>'
 +'<h1>Хроматека Полесья — цвет под контролем</h1>'
 +'<p class="lead">Единая цифровая среда химической лаборатории: рецептуры и пошаговые программы крашения, паспорт оборудования, методики контроля, расчёт доз и ИИ-ассистент технолога.</p>'
 +'<p class="cta"><a class="btn" href="/programs">Программы крашения</a><a class="btn ghost" href="/studio">Студия технолога</a><a class="btn ghost" href="/calc">Калькулятор доз</a></p></div>'
 +'<section class="metrics" aria-label="Показатели базы">'+METRICS.map(m=>'<div class="metric '+m[3]+'"><span class="metric-k">'+esc(m[0])+'</span><b>'+m[1]+'</b><span class="metric-s">'+esc(m[2])+'</span></div>').join('')+'</section>'
 +console_
 +'<h2>Разделы</h2><section class="tiles" aria-label="Разделы лаборатории">'+TILES.map((t,i)=>'<a class="tile '+t[5]+'" href="'+t[0]+'">'
  +'<span class="tile-top"><span class="tile-ic">'+svg(t[4])+'</span><span class="tile-ix">'+String(i+1).padStart(2,'0')+'</span></span>'
  +'<span class="tile-title">'+esc(t[1])+'</span><span class="tile-desc">'+esc(t[2])+'</span>'
  +'<span class="tile-foot"><span class="tile-meta">'+esc(t[3])+'</span><span class="tile-go">Открыть<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h13M13 6l6 6-6 6"/></svg></span></span></a>').join('')+'</section>'
 +'<h2>Правила цеха</h2><ol class="protocol">'+RULES.map(r=>'<li>'+esc(r)+'</li>').join('')+'</ol>'
 +'<p class="note">Дозы задаются рецептурной картой тона. Программы проверяются валидатором из '+VRULES.length+' правил; в студии доступно автоматическое и пошаговое ручное исправление.</p>'
 +'<p class="cta"><a class="btn" href="/studio">Открыть валидатор</a> <a class="btn ghost" href="/program9">Аудит программы 9</a></p>';
const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h==='/'?' aria-current="page"':'')+'>'+esc(t)+'</a>').join('');
const html='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="dark"><meta name="theme-color" content="#141a4d">'
 +'<title>Хроматека Полесья — цифровая химическая лаборатория ОАО «Полесье», Пинск</title>'
 +'<meta name="description" content="Интерактивный пульт крашения, рецептуры и пошаговые программы, паспорт оборудования Thies / Bellini / OBEM / STALAM, методики ISO-контроля, калькулятор доз, студия технолога и ИИ-ассистент.">'
 +'<link rel="canonical" href="'+SITE.url+'/"><link rel="icon" href="/assets/polesia-team.svg" type="image/svg+xml" sizes="any"><link rel="icon" href="/assets/polesia-team-32.png" type="image/png" sizes="32x32"><link rel="icon" href="/assets/polesia-team-192.png" type="image/png" sizes="192x192"><link rel="apple-touch-icon" href="/assets/polesia-team-180.png"><link rel="alternate icon" href="/assets/icon.svg"><meta name="application-name" content="ОАО «Полесье»"><link rel="manifest" href="/manifest.webmanifest">'
 +'<meta property="og:title" content="Хроматека Полесья"><meta property="og:description" content="Цифровая лаборатория крашения ОАО «Полесье», Пинск"><meta property="og:type" content="website"><meta property="og:url" content="'+SITE.url+'/">'
 +'<link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css"><link rel="stylesheet" href="/assets/hero.css">'
 +'<script type="application/ld+json">'+JSON.stringify({"@context":"https://schema.org","@type":"Organization",name:SITE.org,email:SITE.email,address:{"@type":"PostalAddress",addressLocality:"Пинск",addressRegion:"Брестская область",addressCountry:"BY"}})+'</script>'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand"><span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span><nav>'+nav+'</nav></header><main id="main">'+body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+' · <a href="mailto:'+SITE.email+'">'+SITE.email+'</a></p><p>Хроматека Полесья · цифровая химическая лаборатория · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script><script src="/assets/hero.js"></script><script src="/assets/agent.js"></script></body></html>';
await fs.writeFile('public/index.html',html,'utf8');
console.log('index.html: пульт + '+TILES.length+' плиток + '+METRICS.length+' метрик');
