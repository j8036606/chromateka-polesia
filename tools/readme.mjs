import fs from 'node:fs/promises';
import {PROGRAMS} from '../public/assets/pdata.js';
import {RULES,DEFAULTS} from '../public/assets/validate.js';
const pkg=JSON.parse(await fs.readFile('package.json','utf8'));
const pages=(await fs.readdir('public')).filter(f=>f.endsWith('.html')).sort();
const assets=(await fs.readdir('public/assets')).filter(f=>/\.(js|css)$/.test(f)).sort();
const tools=(await fs.readdir('tools')).filter(f=>f.endsWith('.mjs')).sort();
const has=async p=>{try{await fs.access(p);return true}catch{return false}};
const read=async p=>{try{return await fs.readFile(p,'utf8')}catch{return ''}};
const sw=await read('public/sw.js');
const fonts=await read('public/assets/fonts.css');
const man=await read('public/manifest.webmanifest');
const steps=PROGRAMS.reduce((s,p)=>s+p.steps.length,0);
const live=PROGRAMS.filter(p=>['p6','p10','p12','p9'].includes(p.id));
const feat=[];
feat.push('- **Программы крашения** — '+live.map(p=>p.id.replace('p','пр. ')).join(', ')+' · '+steps+' технологических шагов с температурными профилями');
feat.push('- **Валидатор программ** — '+RULES.length+' правил (линейное дозирование, свежая вода под щёлочь, полные сливы, мыловка 95–98 °C, порядок ввода, дубли блоков) с автоматическим и пошаговым ручным исправлением');
if(await has('public/assets/studio.js'))feat.push('- **Студия технолога** — журнал партий, брак и перекрасы (канбан + Парето), склад химикатов, KPI right-first-time, каталоги, заметки, редактор программ, калькулятор, графики, рецептуры, журнал проверок, настройки');
if(await has('public/assets/palette.js'))feat.push('- **Командная палитра** — поиск по всему сайту (Ctrl+K или «/»), включая отдельные шаги программ с переходом `/programs?s=014#p9`');
if(await has('public/assets/hero.js'))feat.push('- **Интерактивный пульт крашения** — живой температурный профиль, навески, модуль ванны, вода/пар, подсказки по тону');
if(await has('public/assets/agent.js'))feat.push('- **ИИ-ассистент технолога** — база знаний цеха + опциональный внешний LLM, расчёты из вопроса, контекст диалога');
if(await has('public/techsheet.html'))feat.push('- **Технологический лист крашения** — форма ХЛ-01: печать A4, копирование сводки партии, выгрузка TXT');
if(await has('public/assets/industrial.js'))feat.push('- **Промышленный UX** — цифровая клавиатура на числовых полях, вибро-отклик и сигналы аварий, автосохранение черновиков, защита от случайного закрытия');
if(sw.includes('SHELL')||sw.includes('PRECACHE'))feat.push('- **Автономное PWA** — Service Worker (Cache First → Network Fallback), прекэш страниц, стилей, скриптов и шрифтов; работает без интернета');
if(man)feat.push('- **Устанавливаемое приложение** — manifest.webmanifest, иконки 192/512 + maskable, ярлыки быстрого доступа');
if(fonts.includes('@font-face'))feat.push('- **Собственная типографика** — self-hosted шрифты с кириллическими субсетами ('+(fonts.match(/@font-face/g)||[]).length+' начертаний), без внешних CDN');
feat.push('- **Палитра Полесья** — болотно-сосновая доминанта, клюква, мёд, мох, лён; таблицы «бумага», контраст для长时间 работы оператора');
feat.push('- **Безопасность** — CSP, HSTS, COOP/CORP, HttpOnly+Secure+SameSite cookie, CSRF-токен, timing-safe сравнение пароля, rate-limit, санитизация ввода, защита CSV-инъекций');
const rows=live.map(p=>'| '+p.name+' | '+p.steps.length+' | '+p.tone+' |').join('\n');
const md=`# Хроматека Полесья · Chromateka Polesia

Цифровая среда химической лаборатории **ОАО «Полесье»** (г. Пинск, Брестская область, Беларусь):
расчёт, контроль и управление программами крашения текстильного производства.

Проект работает **без сборщика и без сторонних фреймворков**: чистый Node ESM, статические страницы,
Vanilla JS-модули и серверлесс-функции. Разрабатывается и тестируется локально в **Termux на Android**.

## Возможности

${feat.join('\n')}

## Действующие программы

| Программа | Шагов | Тон |
|---|---|---|
${rows}

Валидатор: **${RULES.length} правил**, паспорт аппарата до **${DEFAULTS.maxTemp} °C**.

## Стек

- Node.js ≥ 20 (ESM), без npm-зависимостей
- Статический фронтенд: HTML5 + CSS-переменные + Vanilla JS-модули
- API: серверлесс-функции Node (\`api/\`), совместимы с Vercel
- Хранение данных оператора: \`localStorage\` (партии, заметки, каталоги, черновики)
- Опционально: Upstash Redis REST (постоянные рецептуры), внешний OpenAI-совместимый LLM

## Структура

\`\`\`
api/            серверлесс-эндпоинты (login, me, recipes, machines, agent)
public/         готовый сайт (${pages.length} страниц)
public/assets/  стили, модули, шрифты, иконки (${assets.length} js/css)
src/content.mjs доменные данные: оборудование, рецептуры, статьи, словарь
tools/          генераторы и проверки (${tools.length} скриптов)
build.mjs       генератор основных страниц
dev-server.mjs  локальный сервер разработки (:8080)
server.mjs      production-сервер (:3000)
\`\`\`

## Команды

\`\`\`bash
npm run build     # полная сборка: шрифты → страницы → индексы → постобработка
npm run dev       # локальный сервер разработки → http://localhost:8080
npm start         # production-сервер → http://localhost:3000
npm run check     # синтаксис всех скриптов + разметка страниц
npm run verify    # структурные проверки: программы, шаги, sitemap
npm run smoke     # смоук-тест по живому серверу (нужен npm run dev)
npm test          # check + verify + smoke
\`\`\`

### Termux (Android)

\`\`\`bash
pkg install nodejs-lts git -y
cd ~/chromateka-polesia
npm run build
node dev-server.mjs
\`\`\`

Поиск по сайту: **Ctrl+K** или **/**. Переход к шагу: \`/programs?s=014#p9\`.

## Переменные окружения

| Переменная | Назначение |
|---|---|
| \`AUTH_SECRET\` | случайная строка ≥ 16 символов — HMAC сессий и CSRF |
| \`ADMIN_USER\` / \`ADMIN_PASS\` | учётные данные администратора |
| \`UPSTASH_REDIS_REST_URL\` / \`UPSTASH_REDIS_REST_TOKEN\` | опционально: постоянное хранение рецептур |
| \`AI_API_URL\` / \`AI_API_KEY\` / \`AI_MODEL\` | опционально: внешний LLM для ассистента |

В production вход отключается (HTTP 503), если \`AUTH_SECRET\` или \`ADMIN_PASS\` не заданы —
защита от дефолтных учётных данных. Секреты хранятся только в переменных окружения, \`.env\` не коммитится.

## Деплой

1. Push в \`github.com/j8036606/chromateka-polesia\`
2. Vercel → **Add New → Project → Import** репозитория
3. Framework Preset: **Other**, Output Directory: **public**, Build Command: пусто
4. Добавить переменные окружения → **Deploy**
5. CI (\`.github/workflows/ci.yml\`) прогоняет проверки и смоук-тест на каждый push

## Тесты

- \`tools/check.mjs\` — синтаксис скриптов, \`lang\`, \`title\`, отсутствие inline-стилей (CSP)
- \`tools/verify.mjs\` — наличие страниц, число шагов программ, маркеры, sitemap
- \`tools/smoke.mjs\` — живые ответы страниц и API, шрифты, поиск, модули студии

---

ОАО «Полесье» · Пинск · j8036606@gmail.com
`;
await fs.writeFile('README.md',md.replace('长时间','длительного'),'utf8');
console.log('README.md: '+pages.length+' страниц, '+live.length+' программ, '+steps+' шагов, '+RULES.length+' правил');
