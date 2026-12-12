import fs from 'node:fs/promises';
import {SITE,NAV} from '../src/content.mjs';
import {PROGRAMS} from '../public/assets/pdata.js';
const esc=s=>String(s??'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
const LIST=PROGRAMS.filter(p=>['p6','p10','p12','p9'].includes(p.id));
const MACH=['Эко-блок 1350 (T858)','Thies TRD (Setex 737 XL)','Bellini Leonardo 680','STALAM RF'];
const F=[
 ['batch','Партия №','text'],['date','Дата','date'],['operator','Оператор / смена','text'],
 ['load','Загрузка пряжи, кг','number'],['vol','Объём ванны, л','number'],
 ['dye','Краситель, % owf','number'],['salt','Соль NaCl, г/л','number'],['soda','Сода кальц., г/л','number'],
 ['caustic','Каустик 100 %, г/л','number'],['acid','Уксус 80 %, г/л','number'],['soap','Моющее, г/л','number'],['seq','Секвестрант, г/л','number']
];
const numAttrs=' inputmode="decimal" pattern="[0-9]*" step="any" enterkeyhint="done" autocomplete="off"';
const body='<span class="kicker">Цеховая отчётность · форма ХЛ-01</span><h1>Технологический лист крашения</h1>'
 +'<p class="lead">Чистый лист для печати A4 и сводка партии в буфер обмена. Навески, режимные параметры, температурный профиль, полный маршрут шагов и результат валидатора — из действующей программы.</p>'
 +'<form id="tsform" class="panelbox ts-controls" novalidate><div class="grid2">'
 +'<label for="ts-prog">Программа крашения<select id="ts-prog" data-ts-f="prog">'
 +LIST.map(p=>'<option value="'+p.id+'">'+esc(p.name)+'</option>').join('')+'</select></label>'
 +'<label for="ts-machine">Аппарат<select id="ts-machine" data-ts-f="machine">'
 +MACH.map(m=>'<option value="'+esc(m)+'">'+esc(m)+'</option>').join('')+'</select></label>'
 +F.map(f=>'<label for="ts-'+f[0]+'">'+esc(f[1])+'<input id="ts-'+f[0]+'" data-ts-f="'+f[0]+'" type="'+f[2]+'"'+(f[2]==='number'?numAttrs:'')+'></label>').join('')
 +'</div><label for="ts-note">Примечания технолога<textarea id="ts-note" data-ts-f="note"></textarea></label>'
 +'<div class="ts-actions"><button class="btn" type="button" data-ts="print">Печать A4</button>'
 +'<button class="btn ghost" type="button" data-ts="copy">Копировать сводку</button>'
 +'<button class="btn ghost" type="button" data-ts="txt">Скачать TXT</button>'
 +'<button class="btn ghost" type="button" data-ts="preset">Нормы тона</button>'
 +'<button class="btn ghost" type="button" data-ts="reset">Сброс</button></div>'
 +'<div class="autosave-chip" id="ts-toast"><span class="ac-t">Черновик параметров сохраняется автоматически</span></div>'
 +'</form><div id="ts-doc"></div>'
 +'<p class="cta"><a class="btn ghost" href="/programs">Все программы</a> <a class="btn ghost" href="/studio">Студия технолога</a></p>';
const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h==='/techsheet'?' aria-current="page"':'')+'>'+esc(t)+'</a>').join('');
const html='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
 +'<meta name="color-scheme" content="dark"><meta name="theme-color" content="#071411">'
 +'<title>Технологический лист крашения — Хроматека Полесья</title>'
 +'<meta name="description" content="Формирование технологического листа крашения: навески химикатов, режимные параметры, температурный профиль, пошаговый маршрут и валидация. Печать A4 и копирование сводки партии.">'
 +'<link rel="canonical" href="'+SITE.url+'/techsheet"><link rel="manifest" href="/manifest.webmanifest">'
 +'<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg">'
 +'<link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css">'
 +'<link rel="stylesheet" href="/assets/industrial.css"><link rel="stylesheet" href="/assets/techsheet.css">'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand"><span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span><nav>'+nav+'</nav></header>'
 +'<main id="main">'+body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+'</p><p>Хроматека Полесья · технологический лист · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script><script src="/assets/industrial.js"></script>'
 +'<script type="module" src="/assets/techsheet.js"></script></body></html>';
await fs.writeFile('public/techsheet.html',html,'utf8');
console.log('techsheet.html: '+LIST.length+' программ, '+F.length+' параметров, печать A4 + буфер обмена');
