import {json,body,rate,ip,clean,getRecipes} from './_lib.js';
const KB=[
 ['t737','T737 XL — контроллер Setex 737 XL на струйных машинах Thies TRD/Soft-TRD (140 °C, 3,5 бар), предшественник T858.'],
 ['t858','T858 — контроллер Thies eco-bloc 1350 (SEDO, Windows CE, touch 640x480); программы 6/10/12.'],
 ['bellini','Loris Bellini Leonardo — автоклав крашения пряжи; Leonardo — процесс-контроллер/host-ПО; поставщик OBEM SpA, Biella.'],
 ['obem','OBEM S.p.A, Via alla Brignana 21, Biella — изготовитель/поставщик; APP/ITEM API/CA/1750/1500 — инвентарный код.'],
 ['stalam','STALAM — сушилка пряжи после крашения.'],
 ['мылов','Мыловка при 98 °C с мыловочным агентом 10-20 мин; для чёрного ×2.'],
 ['дозир','Дозирование ЛИНЕЙНОЕ по времени (градиент 0) при изотерме 60 °C; сода/каустик только в свежей воде.'],
 ['слив','Сливы ПОЛНЫЕ перед нейтрализацией и выгрузкой; частичные только для освобождения объёма под доввод.'],
 ['ph','pH: нейтрализация 6,5-7,0; фиксация 11-13.'],
 ['соль','Соль перед красителем; краситель перед щёлочью. NaCl 10-100 г/л по тону.']
];
export default async function(req,res){if(req.method!=='POST')return json(res,{error:'method'},405);
 if(!rate(ip(req),'agent',20,60000))return json(res,{error:'rate'},429);
 const q=clean((await body(req)).q).toLowerCase();
 if(process.env.AI_API_KEY&&process.env.AI_API_URL){try{const r=await fetch(process.env.AI_API_URL,{method:'POST',headers:{'Content-Type':'application/json',Authorization:'Bearer '+process.env.AI_API_KEY},body:JSON.stringify({model:process.env.AI_MODEL||'gpt-4o-mini',messages:[{role:'system',content:'Ты технолог-колорист ОАО Полесье (Пинск). Отвечай кратко по-русски о крашении хлопка активными красителями и оборудовании Thies/Bellini/OBEM/STALAM.'},{role:'user',content:q}]})});const j=await r.json();return json(res,{answer:j.choices?.[0]?.message?.content||'нет ответа',source:'llm'});}catch{}}
 const hits=KB.filter(k=>q.includes(k[0])).map(k=>k[1]);
 const rec=(await getRecipes()).filter(r=>q.includes(String(r.tone).toLowerCase())).map(r=>r.name+' ('+r.tone+', фиксация '+r.fix+')');
 const answer=hits.length||rec.length?[...hits,...(rec.length?['Рецептуры: '+rec.join('; ')]:[])].join(' ')
  :'Я агент Хроматеки. Спросите про T858 / 737 XL / Bellini Leonardo / OBEM / STALAM, мыловку, дозирование, сливы, pH, соль или тон (светлый/средний/тёмный/чёрный).';
 json(res,{answer,source:'kb'});}
