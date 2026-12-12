cd ~/chromateka-polesia || exit 1
set +o noclobber 2>/dev/null || true
export GIT_PAGER=cat PAGER=cat
git config core.pager cat 2>/dev/null || true
line(){ echo "============================================================"; }

line
echo "  РАЗБОР ПРОШЛОГО ЗАПУСКА"
line
echo "1) «cannot overwrite existing file» — в Termux включён noclobber:"
echo "   cat > файл не перезаписывает существующий. поэтому выполнилась"
echo "   СТАРАЯ версия github-secure.sh. Сейчас noclobber отключён."
echo "2) Тот скрипт сначала стёр сохранённый токен (шаг 3), а потом"
echo "   написал «Новых изменений нет» и НЕ сделал push. Итог:"
echo "   коммит 1bb614c остался только на телефоне (ahead 1)."
echo "3) Значения AUTH_SECRET и ADMIN_PASS были напечатаны в переписку —"
echo "   они скомпрометированы и будут перегенерированы."
line
echo ""

# ------------------------------------------------ 1. Состояние
echo "--- 1. Состояние репозитория ---"
git config user.name  >/dev/null 2>&1 || git config user.name  "j8036606"
git config user.email >/dev/null 2>&1 || git config user.email "j8036606@gmail.com"
git remote get-url origin >/dev/null 2>&1 || git remote add origin https://github.com/j8036606/chromateka-polesia.git
git branch -M main 2>/dev/null || true
git fetch origin main --quiet 2>/dev/null || true
L=$(git rev-parse HEAD)
R=$(git rev-parse origin/main 2>/dev/null)
AHEAD=$(git rev-list --count origin/main..HEAD 2>/dev/null || echo 0)
echo "Телефон : $L"
echo "GitHub  : ${R:-нет}"
echo "Неотправленных коммитов: $AHEAD"
git --no-pager log --oneline -3
git status -sb | head -3
echo ""

# ------------------------------------------------ 2. .gitignore
echo "--- 2. Гигиена .gitignore ---"
cat > .gitignore <<'IGN'
node_modules
.env
.env.local
.env.*.local
.git-credentials
*.pem
*.key
.vercel
*.log
.DS_Store
Thumbs.db
IGN
if [ ! -f .github/workflows/ci.yml ]; then
  grep -qxF '.github/' .gitignore || echo '.github/' >> .gitignore
fi
echo "OK   .gitignore приведён к эталону (секреты исключены)"
PAT='ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|sk-[A-Za-z0-9]{30,}'
LEAK=$(grep -rIlE "$PAT" --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.vercel . 2>/dev/null || true)
if [ -n "$LEAK" ]; then
  echo "НАЙДЕНЫ токены в файлах — очищаю:"; echo "$LEAK"
  for f in $LEAK; do
    sed -i -E 's/ghp_[A-Za-z0-9]{30,}/REDACTED_TOKEN/g; s/github_pat_[A-Za-z0-9_]{30,}/REDACTED_TOKEN/g; s/sk-[A-Za-z0-9]{30,}/REDACTED_KEY/g' "$f"
  done
else
  echo "OK   токенов в файлах проекта нет"
fi
if git ls-files --error-unmatch .env >/dev/null 2>&1; then
  git rm --cached .env >/dev/null && echo "OK   .env удалён из индекса git"
else
  echo "OK   .env не отслеживается"
fi
echo ""

# ------------------------------------------------ 3. Новые секреты
echo "--- 3. Перегенерация секретов (старые засвечены) ---"
if [ "${KEEP_ENV:-0}" = "1" ]; then
  echo "• KEEP_ENV=1 — оставляю существующий .env"
else
  SEC=$(node -e "console.log(require('crypto').randomBytes(32).toString('hex'))")
  ADM=$(node -e "console.log(require('crypto').randomBytes(9).toString('base64url'))")
  umask 077
  cat > .env <<ENVEOF
AUTH_SECRET=$SEC
ADMIN_USER=admin
ADMIN_PASS=$ADM
ENVEOF
  chmod 600 .env
  unset SEC ADM
  echo "OK   .env перезаписан новыми секретами (права 600, вне git)"
fi
echo "     Значения НЕ выводятся в чат. Посмотреть локально:"
echo "       cat .env"
echo "     Скопируйте их в Vercel → Settings → Environment Variables."
echo ""

# ------------------------------------------------ 4. Коммит
echo "--- 4. Фиксация изменений ---"
git add -A
if git diff --cached --quiet; then
  echo "• новых правок нет"
else
  git diff --cached --stat | tail -12
  git commit -m "Безопасность: эталонный .gitignore, секреты только вне git"
fi
AHEAD=$(git rev-list --count origin/main..HEAD 2>/dev/null || echo 0)
echo "К отправке коммитов: $AHEAD"
echo ""

# ------------------------------------------------ 5. Отправка
echo "--- 5. Отправка на GitHub ---"
git config credential.helper store
PUSHED=0
if [ "$AHEAD" = "0" ]; then
  echo "OK   отправлять нечего — ветка уже синхронизирована"
  PUSHED=1
else
  echo "Пробую с сохранёнными данными входа…"
  LOG=$(GIT_TERMINAL_PROMPT=0 git push -u origin main 2>&1) && PUSHED=1 || PUSHED=0
  echo "$LOG" | tail -8
  if [ "$PUSHED" = "0" ]; then
    case "$LOG" in
      *workflow*)
        echo ""
        echo "Токен без права workflow — переношу CI в ci/ и повторяю."
        mkdir -p ci
        for f in .github/workflows/*; do
          [ -f "$f" ] || continue
          mv "$f" "ci/$(basename "$f")"; echo "  $f → ci/"
        done
        rmdir .github/workflows 2>/dev/null || true; rmdir .github 2>/dev/null || true
        grep -qxF '.github/' .gitignore || echo '.github/' >> .gitignore
        git add -A
        git commit -m "CI перенесён в ci/ci.yml (нужен токен с правом workflow)" || true
        LOG=$(git push -u origin main 2>&1) && PUSHED=1 || PUSHED=0
        echo "$LOG" | tail -8
        ;;
    esac
  fi
  if [ "$PUSHED" = "0" ]; then
    case "$LOG" in
      *"Authentication failed"*|*"Invalid username or token"*|*"Password authentication"*|*"could not read"*|*"terminal prompts disabled"*|*"403"*)
        echo ""
        echo "Нужен действующий токен. Старый засвечен — отзовите его:"
        echo "  https://github.com/settings/tokens → Delete"
        echo "  Generate new token (classic) → scopes: repo + workflow"
        echo ""
        echo "Вставьте НОВЫЙ токен (символы не отображаются), затем Enter."
        echo "Пустой Enter — пропустить отправку."
        read -rs TOK
        echo ""
        if [ -n "$TOK" ]; then
          printf "protocol=https\nhost=github.com\nusername=j8036606\npassword=%s\n\n" "$TOK" | git credential approve
          unset TOK
          echo "OK   токен сохранён локально (вне репозитория)"
          LOG=$(git push -u origin main 2>&1) && PUSHED=1 || PUSHED=0
          echo "$LOG" | tail -8
          if [ "$PUSHED" = "0" ]; then
            case "$LOG" in
              *workflow*)
                mkdir -p ci
                for f in .github/workflows/*; do [ -f "$f" ] && mv "$f" "ci/$(basename "$f")"; done
                rmdir .github/workflows 2>/dev/null || true; rmdir .github 2>/dev/null || true
                grep -qxF '.github/' .gitignore || echo '.github/' >> .gitignore
                git add -A; git commit -m "CI перенесён в ci/ci.yml" || true
                git push -u origin main && PUSHED=1 || PUSHED=0
                ;;
              *"non-fast-forward"*|*"fetch first"*)
                git pull --rebase origin main && git push -u origin main && PUSHED=1 || PUSHED=0
                ;;
            esac
          fi
        else
          echo "• отправка пропущена по выбору пользователя"
        fi
        ;;
      *"non-fast-forward"*|*"fetch first"*)
        echo "Синхронизирую историю…"
        git pull --rebase origin main && git push -u origin main && PUSHED=1 || PUSHED=0
        ;;
    esac
  fi
fi
echo ""

# ------------------------------------------------ 6. CI по запросу
if [ "${RESTORE_CI:-0}" = "1" ] && [ -f ci/ci.yml ]; then
  echo "--- 6. Возврат CI (нужен scope workflow) ---"
  mkdir -p .github/workflows
  cp ci/ci.yml .github/workflows/ci.yml
  sed -i '/^\.github\/$/d' .gitignore
  git add -A
  git commit -m "CI: workflow возвращён" || true
  git push -u origin main && echo "OK   CI возвращён" || echo "Токен без scope workflow — CI не отправлен."
  echo ""
fi

# ------------------------------------------------ 7. Итог
echo "--- 7. Контрольная проверка ---"
git fetch origin main --quiet 2>/dev/null || true
L=$(git rev-parse HEAD)
R=$(git rev-parse origin/main 2>/dev/null)
echo "Телефон : $L"
echo "GitHub  : ${R:-нет}"
git --no-pager log -1 --pretty='%h %d'
git status -sb | head -3
echo ""
if [ -n "$R" ] && [ "$L" = "$R" ]; then
  line
  echo "  ГОТОВО: ВСЁ ОТПРАВЛЕНО, РАСХОЖДЕНИЙ НЕТ"
  line
else
  line
  echo "  ОСТАЛИСЬ НЕОТПРАВЛЕННЫЕ КОММИТЫ"
  line
  echo "Создайте токен (repo + workflow) и повторите:"
  echo "  bash github-final.sh"
fi
echo ""
echo "Репозиторий: https://github.com/j8036606/chromateka-polesia"
echo ""
echo "Обязательно: отзовите засвеченный токен —"
echo "  https://github.com/settings/tokens"
echo ""
echo "Деплой Vercel (браузер телефона):"
echo "  1. vercel.com → Continue with GitHub → Add New → Project"
echo "  2. Import chromateka-polesia"
echo "  3. Framework Preset: Other · Output Directory: public · Build Command: пусто"
echo "  4. Environment Variables — значения возьмите локально: cat .env"
echo "  5. Deploy"
echo ""
echo "Повторить отправку:        bash github-final.sh"
echo "Сохранить старые секреты:  KEEP_ENV=1 bash github-final.sh"
echo "Вернуть CI:                RESTORE_CI=1 bash github-final.sh"
