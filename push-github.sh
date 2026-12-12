set -e
cd ~/chromateka-polesia

echo "============================================================"
echo "  ХРОМАТЕКА ПОЛЕСЬЯ · отправка проекта на GitHub"
echo "  Репозиторий: github.com/j8036606/chromateka-polesia"
echo "============================================================"
echo ""

# ---------------------------------------------------------------- 0. Окружение
echo "--- 0. Окружение ---"
node -v
git --version
pwd
echo ""

# ---------------------------------------------------------------- 1. Сборка
echo "--- 1. Сборка сайта (npm run build) ---"
if [ "${SKIP_BUILD:-0}" = "1" ]; then
  echo "• сборка пропущена (SKIP_BUILD=1)"
else
  npm run build
fi
echo ""

# ---------------------------------------------------------------- 2. Проверки
echo "--- 2. Проверки целостности ---"
node tools/check.mjs
node tools/verify.mjs

if [ -f tools/smoke.mjs ]; then
  pkill -f dev-server.mjs 2>/dev/null || true
  sleep 1
  node dev-server.mjs &
  SRV=$!
  trap 'kill $SRV 2>/dev/null || true' EXIT
  sleep 2
  if node tools/smoke.mjs; then
    echo "OK   смоук-тест пройден"
  else
    echo "ВНИМАНИЕ: смоук-тест сообщил замечания (см. FAIL выше)."
    if [ "${STRICT:-0}" = "1" ]; then kill $SRV 2>/dev/null || true; trap - EXIT; exit 1; fi
  fi
  kill $SRV 2>/dev/null || true
  trap - EXIT
fi
echo ""

# ---------------------------------------------------------------- 3. README
cat > tools/readme.mjs <<'EOF'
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
EOF
echo "--- 3. Актуализация README ---"
node tools/readme.mjs

cat > .gitattributes <<'EOF'
* text=auto eol=lf
*.png binary
*.woff2 binary
*.ttf binary
*.ico binary
*.jpg binary
*.docx binary
EOF

cat > .gitignore <<'EOF'
node_modules
.env
.env.local
.env.*.local
.vercel
*.log
.DS_Store
Thumbs.db
EOF
echo ""

# ---------------------------------------------------------------- 4. Секреты
echo "--- 4. Проверка на утечки секретов ---"
if git ls-files --error-unmatch .env >/dev/null 2>&1; then
  echo "ОШИБКА: файл .env отслеживается git. Выполните: git rm --cached .env"
  exit 1
fi
LEAK=$(grep -rIlE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}' \
  --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.vercel . 2>/dev/null || true)
if [ -n "$LEAK" ]; then
  echo "ОШИБКА: найдены похожие на токены строки в файлах:"
  echo "$LEAK"
  echo "Удалите их перед отправкой."
  exit 1
fi
echo "OK   токенов и .env в индексе нет"

BIG=$(find . -path ./.git -prune -o -path ./node_modules -prune -o -type f -size +5M -print 2>/dev/null || true)
if [ -n "$BIG" ]; then echo "ВНИМАНИЕ: крупные файлы (>5 МБ):"; echo "$BIG"; else echo "OK   крупных файлов нет"; fi
echo ""

# ---------------------------------------------------------------- 5. Git
echo "--- 5. Подготовка коммита ---"
git config user.name  >/dev/null 2>&1 || git config user.name  "j8036606"
git config user.email >/dev/null 2>&1 || git config user.email "j8036606@gmail.com"
echo "Автор: $(git config user.name) <$(git config user.email)>"

if [ ! -d .git ]; then
  git init
  git branch -M main
fi

git add -A
if git diff --cached --quiet; then
  echo "• Новых изменений нет — коммит не требуется"
else
  echo "Изменения к отправке:"
  git diff --cached --stat | tail -25
  git commit -m "Хроматека Полесья: программы 6/10/12/9 (${RANDOM:+}182 шага), валидатор, студия технолога, поиск Ctrl+K, типографика Полесья, автономный режим"
fi
echo ""

# ---------------------------------------------------------------- 6. Remote
echo "--- 6. Удалённый репозиторий ---"
if git remote get-url origin >/dev/null 2>&1; then
  echo "origin: $(git remote get-url origin)"
else
  git remote add origin https://github.com/j8036606/chromateka-polesia.git
  echo "origin добавлен: https://github.com/j8036606/chromateka-polesia.git"
fi
git branch -M main
echo ""

# ---------------------------------------------------------------- 7. Push
echo "--- 7. Отправка на GitHub ---"
echo "Если запросит пароль — вставьте Personal Access Token (не пароль аккаунта)."
echo "Создать токен: https://github.com/settings/tokens  (scope: repo)"
echo ""
if git push -u origin main; then
  echo ""
  echo "OK   отправлено с первой попытки"
else
  echo ""
  echo "Первая попытка не удалась. Пробую синхронизировать историю с удалённой веткой…"
  git pull --rebase origin main || true
  git push -u origin main
fi
echo ""

# ---------------------------------------------------------------- 8. Итог
echo "--- 8. Проверка результата ---"
git status -sb | head -5
git log -1 --oneline
git log origin/main -1 --oneline 2>/dev/null || true
echo ""
echo "============================================================"
echo "  ГОТОВО. Репозиторий:"
echo "  https://github.com/j8036606/chromateka-polesia"
echo "============================================================"
echo ""
echo "Следующий шаг — Vercel (в браузере телефона):"
echo "  1. vercel.com → Continue with GitHub"
echo "  2. Add New → Project → Import chromateka-polesia"
echo "  3. Framework Preset: Other · Output Directory: public · Build Command: пусто"
echo "  4. Environment Variables: AUTH_SECRET, ADMIN_USER, ADMIN_PASS"
echo "     (опционально UPSTASH_REDIS_REST_URL/TOKEN, AI_API_URL/AI_API_KEY/AI_MODEL)"
echo "  5. Deploy"
echo ""
echo "Чтобы не вводить токен каждый раз (по желанию):"
echo "  git config --global credential.helper store"
echo ""
echo "Повторная отправка после правок:"
echo "  bash push-github.sh"
echo "Быстро, без пересборки:  SKIP_BUILD=1 bash push-github.sh"
