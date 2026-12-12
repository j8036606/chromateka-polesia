import fs from 'node:fs/promises';
const DIR='public/assets/fonts';
const CY='U+0301,U+0400-045F,U+0490-0491,U+04B0-04B1,U+2116';
const LA='U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+2074,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD';
const FAM=[
 {slug:'oswald',fam:'Chroma Display',weight:'200 700',static:false,ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/oswald/Oswald%5Bwght%5D.ttf'},
 {slug:'golos-text',fam:'Chroma Text',weight:'400 900',static:false,ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/golostext/GolosText%5Bwght%5D.ttf'},
 {slug:'jetbrains-mono',fam:'Chroma Mono',weight:'100 800',static:false,ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf'},
 {slug:'pt-serif',fam:'Chroma Serif',weight:'400',static:true,ttf:''}
];
await fs.mkdir(DIR,{recursive:true});
async function grab(urls,path,min){
 try{if((await fs.stat(path)).size>min)return true;}catch{}
 for(const u of urls){
  if(!u)continue;
  try{const r=await fetch(u,{signal:AbortSignal.timeout(20000),redirect:'follow'});
   if(!r.ok)continue;const b=Buffer.from(await r.arrayBuffer());
   if(b.length>min){await fs.writeFile(path,b);return true;}
  }catch{}
 }
 return false;
}
const faces=[];let ok=0,preload='';
for(const f of FAM){
 let any=false;
 for(const [sub,range] of [['cyrillic',CY],['latin',LA]]){
  const file=f.slug+'-'+sub+'.woff2',path=DIR+'/'+file;
  const base='https://cdn.jsdelivr.net/fontsource/fonts/'+f.slug+'@latest/'+sub;
  const urls=f.static?[base+'-400-normal.woff2',base+'-700-normal.woff2']:[base+'-wght-normal.woff2',base+'-500-normal.woff2',base+'-400-normal.woff2'];
  if(await grab(urls,path,2500)){
   ok++;any=true;
   faces.push("@font-face{font-family:'"+f.fam+"';src:url('/assets/fonts/"+file+"') format('woff2');font-weight:"+f.weight+";font-style:normal;font-display:swap;unicode-range:"+range+";}");
   if(f.slug==='golos-text'&&sub==='cyrillic')preload=file;
   console.log('OK   '+f.fam+' · '+sub+' · '+Math.round((await fs.stat(path)).size/1024)+' КБ');
  }
 }
 if(!any&&f.ttf){
  const path=DIR+'/'+f.slug+'.ttf';
  if(await grab([f.ttf],path,20000)){ok++;faces.push("@font-face{font-family:'"+f.fam+"';src:url('/assets/fonts/"+f.slug+".ttf') format('truetype-variations');font-weight:"+f.weight+";font-style:normal;font-display:swap;}");
   console.log('OK   '+f.fam+' · полный TTF (запасной источник)');}
 }
 if(!any&&!f.ttf)console.log('• '+f.fam+' недоступен — работает системный запасной стек');
}
await fs.writeFile('public/assets/fonts.css',"/* Chromateka Polesia — собственная типографика: Golos Text + Oswald + JetBrains Mono + PT Serif (Cyrillic, self-hosted) */\n"+faces.join('\n')+'\n','utf8');
await fs.writeFile('public/assets/fonts.preload.txt',preload||'oswald-cyrillic.woff2','utf8');
console.log('fonts.css: '+ok+' файлов шрифтов подключено');
