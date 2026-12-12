const $=id=>document.getElementById(id);
const f=document.getElementById('calc');
const n=id=>Math.max(0,parseFloat($(id).value)||0);
const r=(v,d=2)=>Number(v.toFixed(d)).toLocaleString('ru-RU');
function calc(){
 const load=n('load'),vol=n('vol'),dye=n('dye'),salt=n('salt'),soda=n('soda'),caustic=n('caustic'),acid=n('acid'),soap=n('soap');
 const kg=(gl)=>gl*vol/1000;
 const rows=[
  ['Модуль ванны (LR)',load?'1 : '+r(vol/load,1):'—'],
  ['Краситель, кг',r(dye/100*load,3)],
  ['Соль NaCl, кг',r(kg(salt))],
  ['Сода кальцинированная, кг',r(kg(soda))],
  ['Каустик 100 %, кг',r(kg(caustic))],
  ['Каустик 50 % раствор, кг',r(kg(caustic)*2)],
  ['Уксус 80 %, кг (на 1 нейтрализацию)',r(kg(acid))],
  ['Мыловочный агент, кг (на 1 цикл)',r(kg(soap))],
  ['Глауберова соль вместо NaCl, кг',r(kg(salt)*2)],
  ['Суммарная химия (без красителя), кг',r(kg(salt)+kg(soda)+kg(caustic)+kg(acid)+kg(soap))]
 ];
 document.getElementById('calcout').innerHTML=rows.map(x=>'<tr><th>'+x[0]+'</th><td><b>'+x[1]+'</b></td></tr>').join('');
}
f.addEventListener('submit',e=>{e.preventDefault();calc();});
f.addEventListener('reset',()=>setTimeout(calc,0));
calc();
