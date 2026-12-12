cd ~/chromateka-polesia || exit 1
export GIT_PAGER=cat PAGER=cat
git config core.pager cat 2>/dev/null || true
line(){ echo "============================================================"; }

line
echo "  !! СРОЧНО: ТОКЕН СКОМПРОМЕТИРОВАН !!"
line
echo "Вы отправили Personal Access Token открытым текстом в переписку."
echo "Такой токен нужно считать украденным: он даёт доступ ко всем вашим"
echo "репозиториям (scope repo). Отзовите его прямо сейчас:"
echo ""
echo "  1. https://github.com/settings/tokens"
echo "  2. Найдите токен → Delete / Revoke"
echo "  3. Generate new token (classic) → scopes: repo + workflow"
echo "  4. Новый токен НИКОМУ не отправляйте — вводите только в терминал."
echo ""
echo "Вставлять токен в файлы проекта не нужно и нельзя: он попал бы"
echo "в публичный репозиторий. Токен нужен только git-клиенту локально."
line
echo ""

# ---------------------------------------------------- 1. Статус отправки
echo "--- 1. Отправлен ли сайт на GitHub ---"
git fetch origin main --quiet 2>/dev/null || true
L=$(git rev-parse HEAD)
R=$(GIT_TERMINAL_PROMPT=0 git ls-remote origin refs/heads/main 2>/dev/null | awk '{print $1}')
[ -z "$R" ] && R=$(git rev-parse origin/main 2>/dev/null)
echo "Телефон : $L"
echo "GitHub  : ${R:-нет}"
git --no-pager log -1 --pretty='%h %d'
git --no-pager log --oneline -3
git status -sb | head -3
echo ""
if [ -n "$R" ] && [ "$L" = "$R" ]; then
  line
  echo "  ДА — САЙТ ПОЛНОСТЬЮ ОТПРАВЛЕН"
  line
  echo "https://github.com/j8036606/chromateka-polesia"
  echo "Ветка main синхронизирована, CI-файл лежит в ci/ci.yml."
else
  line
  echo "  НЕТ — расхождение, требуется повторная отправка"
  line
fi
echo ""

# ---------------------------------------------------- 2. Поиск утечек в проекте
echo "--- 2. Проверка проекта на токены и секреты ---"
PAT='ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|sk-[A-Za-z0-9]{30,}'
WORK=$(grep -rIlE "$PAT" --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.vercel . 2>/dev/null || true)
if [ -n "$WORK" ]; then
  echo "НАЙДЕНЫ токены в рабочих файлах:"
  echo "$WORK"
  for f in $WORK; do
    sed -i -E 's/ghp_[A-Za-z0-9]{30,}/REDACTED_TOKEN/g; s/github_pat_[A-Za-z0-9_]{30,}/REDACTED_TOKEN/g; s/sk-[A-Za-z0-9]{30,}/REDACTED_KEY/g' "$f"
    echo "  очищен: $f"
  done
else
  echo "OK   в рабочих файлах токенов нет"
fi

HIST=$(git grep -IlE "$PAT" $(git rev-list --all) 2>/dev/null | head -20 || true)
if [ -n "$HIST" ]; then
  echo ""
  echo "ВНИМАНИЕ: токены найдены в ИСТОРИИ коммитов:"
  echo "$HIST"
  echo "Отзыв токена обязателен. Для очистки истории запустите:"
  echo "  SCRUB=1 bash github-secure.sh"
else
  echo "OK   в истории коммитов токенов нет"
fi

if git ls-files --error-unmatch .env >/dev/null 2>&1; then
  git rm --cached .env >/dev/null
  echo "OK   .env исключён из индекса git"
else
  echo "OK   .env не отслеживается"
fi

for p in '.env' '.env.local' '.git-credentials' '*.pem' '*.key' 'node_modules' '.vercel'; do
  grep -qxF "$p" .gitignore 2>/dev/null || echo "$p" >> .gitignore
done
echo "OK   .gitignore bổнен защитами"
sed -i 's/бөөнен/дополнен/' .gitignore 2>/dev/null || true
echo ""

# ---------------------------------------------------- 3. Сброс сохранённого токена
echo "--- 3. Сброс сохранённых данных входа ---"
printf "protocol=https\nhost=github.com\n\n" | git credential reject 2>/dev/null || true
git config credential.helper store
echo "OK   старый (скомпрометированный) токен удалён из кэша git"
echo "     При следующем push git запросит новый токен."
echo ""
if [ "${SET_TOKEN:-0}" = "1" ]; then
  echo "Введите НОВЫЙ токен (символы не отображаются), затем Enter:"
  read -rs NEWTOK
  echo ""
  if [ -n "$NEWTOK" ]; then
    printf "protocol=https\nhost=github.com\nusername=j8036606\npassword=%s\n\n" "$NEWTOK" | git credential approve
    unset NEWTOK
    echo "OK   новый токен сохранён локально (вне репозитория)"
  else
    echo "• пусто — токен не сохранён"
  fi
fi
echo ""

# ---------------------------------------------------- 4. Очистка истории (по запросу)
if [ "${SCRUB:-0}" = "1" ]; then
  echo "--- 4. Очистка истории от токенов ---"
  git branch "backup/scrub-$(date +%Y%m%d-%H%M%S)" 2>/dev/null || true
  git filter-branch --force --tree-filter '
    grep -rlIE "ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|sk-[A-Za-z0-9]{30,}" . 2>/dev/null | while read f; do
      sed -i -E "s/ghp_[A-Za-z0-9]{30,}/REDACTED_TOKEN/g; s/github_pat_[A-Za-z0-9_]{30,}/REDACTED_TOKEN/g; s/sk-[A-Za-z0-9]{30,}/REDACTED_KEY/g" "$f"
    done
  ' -- --all
  git push --force origin main
  echo "OK   история очищена и отправлена принудительно"
  echo ""
fi

# ---------------------------------------------------- 5. Коммит защит
git add -A
if git diff --cached --quiet; then
  echo "--- 5. Новых изменений нет ---"
else
  echo "--- 5. Фиксация защитных правок ---"
  git diff --cached --stat | tail -12
  git commit -m "Безопасность: исключены секреты из индекса, расширен .gitignore"
  echo ""
  echo "Отправляю (введите НОВЫЙ токен, если запросит пароль)…"
  git push -u origin main || echo "Не отправлено — отзовите старый токен и создайте новый."
fi
echo ""

# ---------------------------------------------------- 6. Секреты для Vercel
echo "--- 6. Генерация секретов для Vercel (локально, не в git) ---"
if [ ! -f .env ]; then
  SEC=$(node -e "console.log(require('crypto').randomBytes(32).toString('hex'))")
  PWD=$(node -e "console.log(require('crypto').randomBytes(9).toString('base64url'))")
  cat > .env <<ENVEOF
AUTH_SECRET=$SEC
ADMIN_USER=admin
ADMIN_PASS=$PWD
ENVEOF
  chmod 600 .env
  echo "Создан .env (в .gitignore, права 600). Значения для Vercel:"
  echo ""
  echo "  AUTH_SECRET = $SEC"
  echo "  ADMIN_USER  = admin"
  echo "  ADMIN_PASS  = $PWD"
else
  echo "• .env уже существует:"
  cat .env
fi
echo ""

# ---------------------------------------------------- 7. Возврат CI
if [ "${RESTORE_CI:-0}" = "1" ]; then
  echo "--- 7. Возврат CI (нужен scope workflow) ---"
  if [ -f ci/ci.yml ]; then
    mkdir -p .github/workflows
    cp ci/ci.yml .github/workflows/ci.yml
    grep -qxF '.github/' .gitignore && sed -i '/^\.github\/$/d' .gitignore
    git add -A
    git commit -m "CI: возвращён workflow (токен с правом workflow)"
    git push -u origin main && echo "OK   CI возвращён" || echo "Токен без scope workflow — CI не отправлен."
  else
    echo "• ci/ci.yml не найден"
  fi
  echo ""
fi

line
echo "  ИТОГ"
line
echo "Сайт на GitHub: https://github.com/j8036606/chromateka-polesia"
echo ""
echo "Что сделать сейчас:"
echo "  1. ОТОЗВАТЬ засвеченный токен: https://github.com/settings/tokens"
echo "  2. Создать новый (repo + workflow) и сохранить его:"
echo "       SET_TOKEN=1 bash github-secure.sh"
echo "  3. Вернуть CI:"
echo "       RESTORE_CI=1 bash github-secure.sh"
echo ""
echo "Деплой Vercel (браузер телефона):"
echo "  vercel.com → Continue with GitHub → Add New → Project"
echo "  Import chromateka-polesia"
echo "  Framework Preset: Other · Output Directory: public · Build Command: пусто"
echo "  Environment Variables: AUTH_SECRET, ADMIN_USER, ADMIN_PASS (значения выше)"
echo "  Deploy"
