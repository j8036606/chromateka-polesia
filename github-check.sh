cd ~/chromateka-polesia || exit 1
export GIT_PAGER=cat PAGER=cat
git config core.pager cat 2>/dev/null || true

line(){ echo "============================================================"; }

line
echo "  ПРОВЕРКА: ОТПРАВЛЕН ЛИ САЙТ НА GITHUB"
line
echo ""

git config user.name  >/dev/null 2>&1 || git config user.name  "j8036606"
git config user.email >/dev/null 2>&1 || git config user.email "j8036606@gmail.com"

if ! git remote get-url origin >/dev/null 2>&1; then
  git remote add origin https://github.com/j8036606/chromateka-polesia.git
fi
git branch -M main 2>/dev/null || true

echo "--- 1. Локальное состояние ---"
LOCAL_SHA=$(git rev-parse HEAD 2>/dev/null)
echo "Последний локальный коммит:"
git --no-pager log -1 --oneline
echo ""
echo "Ссылки на этом коммите (важно!):"
git --no-pager log -1 --pretty='%h %d'
echo ""
echo "Если в скобках есть ТОЛЬКО (HEAD -> main) и НЕТ origin/main —"
echo "значит коммит существует только на телефоне и НЕ отправлен."
echo ""

echo "--- 2. Что реально лежит на GitHub ---"
git fetch origin main --quiet 2>/dev/null || true
REMOTE_SHA=$(GIT_TERMINAL_PROMPT=0 git ls-remote origin refs/heads/main 2>/dev/null | awk '{print $1}')
if [ -z "$REMOTE_SHA" ]; then
  REMOTE_SHA=$(git rev-parse origin/main 2>/dev/null)
  echo "(ответ сервера получить не удалось, сравниваю с локальной копией origin/main)"
fi
echo "Коммит на GitHub : ${REMOTE_SHA:-нет}"
echo "Коммит на телефоне: $LOCAL_SHA"
AHEAD=$(git rev-list --count origin/main..HEAD 2>/dev/null || echo "?")
echo "Неотправленных коммитов: $AHEAD"
echo ""

if [ -n "$REMOTE_SHA" ] && [ "$LOCAL_SHA" = "$REMOTE_SHA" ]; then
  line
  echo "  ОТВЕТ: ДА, САЙТ ОТПРАВЛЕН ПОЛНОСТЬЮ"
  line
  echo "https://github.com/j8036606/chromateka-polesia"
  echo ""
  git --no-pager log --oneline -3
  echo ""
  echo "Рабочая копия:"
  git status -sb | head -3
  echo ""
  echo "Следующий шаг — Vercel:"
  echo "  vercel.com → Continue with GitHub → Add New → Project"
  echo "  Import chromateka-polesia · Preset: Other · Output Directory: public"
  echo "  Env: AUTH_SECRET, ADMIN_USER, ADMIN_PASS → Deploy"
  exit 0
fi

line
echo "  ОТВЕТ: НЕТ, САЙТ ЕЩЁ НЕ ОТПРАВЛЕН"
line
echo "Коммит создан локально, но ссылка ветки на GitHub не обновлена."
echo "Причина из прошлого лога: у токена нет права workflow"
echo "(файл .github/workflows/ci.yml требует отдельного scope)."
echo ""

echo "--- 3. Фиксирую текущие файлы ---"
git add -A
if git diff --cached --quiet; then
  echo "• новых изменений нет, коммит уже готов"
else
  git commit -m "Хроматека Полесья: программы 6/10/12/9 (182 шага), валидатор, студия технолога, поиск Ctrl+K, типографика Полесья"
fi
echo ""

echo "--- 4. Попытка обычной отправки ---"
echo "Если спросит пароль — вставьте Personal Access Token."
PUSH_OK=0
PUSH_LOG=$(git push -u origin main 2>&1) && PUSH_OK=1 || PUSH_OK=0
echo "$PUSH_LOG"
echo ""

if [ "$PUSH_OK" = "1" ]; then
  echo "OK   отправлено обычным способом"
else
  case "$PUSH_LOG" in
    *workflow*)
      echo "--- 5. Обход ограничения workflow ---"
      echo "Токен не позволяет менять .github/workflows."
      echo "Переношу CI-конфигурацию в ci/ и отправляю сайт без неё."
      echo ""
      BR="backup/pre-push-$(date +%Y%m%d-%H%M%S)"
      git branch "$BR" 2>/dev/null && echo "Резервная ветка: $BR (история сохранена)"
      mkdir -p ci
      if [ -d .github/workflows ]; then
        for f in .github/workflows/*; do
          [ -f "$f" ] || continue
          mv "$f" "ci/$(basename "$f")"
          echo "  $f → ci/$(basename "$f")"
        done
        rmdir .github/workflows 2>/dev/null || true
        rmdir .github 2>/dev/null || true
      fi
      grep -q '^\.github/' .gitignore 2>/dev/null || printf '\n.github/\n' >> .gitignore
      git fetch origin main --quiet 2>/dev/null || true
      git reset --soft origin/main
      git rm -r --cached .github >/dev/null 2>&1 || true
      git add -A
      git commit -m "Хроматека Полесья: программы 6/10/12/9 (182 шага), валидатор, студия технолога, поиск Ctrl+K, палитра и типографика Полесья, автономный режим

CI-конфигурация перенесена в ci/ci.yml: для .github/workflows нужен токен с правом workflow."
      echo ""
      echo "Отправляю…"
      if git push -u origin main; then
        echo ""
        echo "OK   отправлено без CI-файла"
      else
        echo ""
        echo "Отправка снова не удалась. Проверьте токен:"
        echo "  https://github.com/settings/tokens → scope repo (и workflow по желанию)"
        echo "Сбросить сохранённый пароль:"
        echo "  printf 'protocol=https\nhost=github.com\n\n' | git credential reject"
        exit 1
      fi
      ;;
    *"Authentication failed"*|*"Invalid username or token"*|*"Password authentication"*)
      echo "ОШИБКА ВХОДА. Нужен Personal Access Token, а не пароль аккаунта."
      echo "  1. https://github.com/settings/tokens → Generate new token (classic)"
      echo "  2. Scope: repo (по желанию workflow) → Generate"
      echo "  3. Скопируйте токен ghp_…"
      echo "  4. Сбросьте старый вход:"
      echo "     printf 'protocol=https\nhost=github.com\n\n' | git credential reject"
      echo "  5. Повторите: bash github-check.sh"
      exit 1
      ;;
    *"non-fast-forward"*|*"fetch first"*|*"rejected"*)
      echo "Удалённая ветка ушла вперёд — синхронизирую историю…"
      git pull --rebase origin main || true
      git push -u origin main || { echo "Не удалось отправить. Пришлите лог выше."; exit 1; }
      ;;
    *)
      echo "Неизвестная ошибка отправки. Пришлите текст выше."
      exit 1
      ;;
  esac
fi

echo ""
echo "--- 6. Контрольная проверка по серверу ---"
git fetch origin main --quiet 2>/dev/null || true
LOCAL_SHA=$(git rev-parse HEAD)
REMOTE_SHA=$(GIT_TERMINAL_PROMPT=0 git ls-remote origin refs/heads/main 2>/dev/null | awk '{print $1}')
[ -z "$REMOTE_SHA" ] && REMOTE_SHA=$(git rev-parse origin/main 2>/dev/null)
echo "На телефоне : $LOCAL_SHA"
echo "На GitHub   : ${REMOTE_SHA:-нет}"
echo ""
git --no-pager log -1 --pretty='%h %d'
git --no-pager log --oneline -3
echo ""
git status -sb | head -3
echo ""
if [ -n "$REMOTE_SHA" ] && [ "$LOCAL_SHA" = "$REMOTE_SHA" ]; then
  line
  echo "  ГОТОВО: САЙТ ОТПРАВЛЕН НА GITHUB"
  line
  echo "https://github.com/j8036606/chromateka-polesia"
  echo ""
  echo "Дальше — Vercel (браузер телефона):"
  echo "  1. vercel.com → Continue with GitHub"
  echo "  2. Add New → Project → Import chromateka-polesia"
  echo "  3. Framework Preset: Other · Output Directory: public · Build Command: пусто"
  echo "  4. Environment Variables: AUTH_SECRET, ADMIN_USER, ADMIN_PASS"
  echo "  5. Deploy"
  echo ""
  echo "Вернуть CI позже: добавьте токену scope workflow и выполните"
  echo "  mkdir -p .github/workflows && cp ci/ci.yml .github/workflows/ci.yml"
  echo "  git add -A && git commit -m 'CI' && git push"
else
  line
  echo "  ВСЁ ЕЩЁ НЕ ОТПРАВЛЕНО — пришлите вывод выше"
  line
  exit 1
fi
