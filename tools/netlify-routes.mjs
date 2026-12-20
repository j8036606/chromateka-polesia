import fs from 'node:fs/promises';
const files=(await fs.readdir('public')).filter(f=>f.endsWith('.html')&&f!=='index.html').sort();
const lines=['# Хроматека Полесья — чистые ссылки (аналог cleanUrls на Vercel)','/  /index.html  200'];
for(const f of files)lines.push('/'+f.replace(/\.html$/,'')+'  /'+f+'  200');
lines.push('','# Серверные функции Netlify','/api/*  /.netlify/functions/:splat  200');
await fs.writeFile('public/_redirects',lines.join('\n')+'\n','utf8');
console.log('_redirects: '+files.length+' маршрутов + /api');
