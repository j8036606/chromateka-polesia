if('serviceWorker' in navigator){addEventListener('load',()=>navigator.serviceWorker.register('/sw.js').catch(()=>{}));}
document.querySelectorAll('[data-year]').forEach(e=>e.textContent=new Date().getFullYear());
