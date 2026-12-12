set -e
cd ~/chromateka-polesia

echo "============================================================"
echo "  ДИАГНОЗ ОТКАЗА PUSH"
echo "============================================================"
echo "GitHub отклонил обновление ветки:"
echo "  refusing to allow a Personal Access Token to create or update"
echo "  workflow .github/workflows/ci.yml without 'workflow' scope"
echo ""
echo "Причина: у вашего токена есть scope 'repo', но НЕТ scope 'workflow'."
echo "GitHub требует отдельное право 'workflow' для любых файлов в .github/workflows/."
echo "Коммит создан локально, файлы переданы, но ссылка ветки не обновлена."
echo "Ничего не потеряно: рабочая копия чистая, история на месте."
echo ""

echo "--- Состояние репозитория ---"
git status -sb | head -3
echo ""
echo "Неотправленные коммиты:"
git log origin/main..HEAD --oneline 2>/dev/null || git log --oneline -5
echo ""
echo "Файлы workflow в неотправленных коммитах:"
git diff --name-only origin/main..HEAD 2>/dev/null | grep '^\.github/workflows/' || echo "  (нет)"
echo ""

MODE=${MODE:-token}

if [ "$MODE" = "token" ]; then
  echo "============================================================"
  echo "  ВАРИАНТ A (рекомендуется): добавить право workflow токену"
  echo "============================================================"
  echo "1. Откройте в браузере: https://github.com/settings/tokens"
  echo "2. Нажмите на свой токен (termux-chromateka)."
  echo "3. В списке scopes отметьте галочку  workflow"
  echo "   (Update GitHub Action workflows). Галочку repo не снимайте."
  echo "4. Внизу нажмите  Update token."
  echo "   Значение токена при этом НЕ меняется — кэш вводить заново не нужно."
  echo ""
  echo "Если вы создали НОВЫЙ токен вместо редактирования старого,"
  echo "сначала сбросьте сохранённые данные входа:"
  echo "   NEW_TOKEN=1 bash push-fix.sh"
  echo ""
  if [ "${NEW_TOKEN:-0}" = "1" ]; then
    echo "Сбрасываю сохранённые данные входа для github.com…"
    printf "protocol=https\nhost=github.com\n\n" | git credential reject 2>/dev/null || true
  fi
  echo "Пробую отправить…"
  echo ""
  if git push -u origin main; then
    echo ""
    echo "OK   отправлено, CI-конфигурация сохранена"
  else
    echo ""
    echo "Токен всё ещё без права workflow."
    echo "Отправьте сайт без CI-файла (CI можно добавить позже через веб-интерфейс):"
    echo "   MODE=noworkflow bash push-fix.sh"
    exit 1
  fi

elif [ "$MODE" = "noworkflow" ]; then
  echo "============================================================"
  echo "  ВАРИАНТ B: отправить без .github/workflows (CI позже)"
  echo "============================================================"
  BR="backup/pre-push-$(date +%Y%m%d-%H%M%S)"
  git branch "$BR"
  echo "Резервная ветка создана: $BR (история сохранена)"
  echo ""
  mkdir -p ci
  if [ -d .github/workflows ]; then
    for f in .github/workflows/*; do
      [ -f "$f" ] || continue
      mv "$f" "ci/$(basename "$f")"
      echo "Перенесён: $f → ci/$(basename "$f")"
    done
    rmdir .github/workflows 2>/dev/null || true
    rmdir .github 2>/dev/null || true
  fi
  if ! grep -q '^\.github/' .gitignore 2>/dev/null; then
    printf '\n.github/\n' >> .gitignore
    echo "В .gitignore добавлено: .github/"
  fi
  echo ""
  echo "Пересобираю неотправленные коммиты без workflow-файлов…"
  git reset --soft origin/main
  git rm -r --cached .github 2>/dev/null || true
  git add -A
  git commit -m "Хроматека Полесья: программы 6/10/12/9 (182 шага), валидатор, студия технолога, поиск Ctrl+K, палитра и типографика Полесья, автономный режим

CI-конфигурация перенесена в ci/ci.yml (для .github/workflows нужен токен с правом workflow)."
  echo ""
  git push -u origin main
  echo ""
  echo "OK   отправлено без CI-файла"
  echo ""
  echo "Как вернуть CI позже (любой способ):"
  echo "  • добавить токену право workflow и выполнить:  MODE=token bash push-fix.sh"
  echo "  • или на GitHub: Add file → Create new file → путь .github/workflows/ci.yml"
  echo "    и вставить содержимое файла ci/ci.yml из репозитория"

else
  echo "Неизвестный MODE=$MODE. Доступно: token | noworkflow"
  exit 1
fi

echo ""
echo "--- Проверка результата ---"
git status -sb | head -3
git log -1 --oneline
git log origin/main -1 --oneline 2>/dev/null || true
echo ""
echo "============================================================"
echo "  Репозиторий:"
echo "  https://github.com/j8036606/chromateka-polesia"
echo "============================================================"
echo ""
echo "Следующий шаг — Vercel (браузер телефона):"
echo "  vercel.com → Continue with GitHub → Add New → Project"
echo "  Import chromateka-polesia"
echo "  Framework Preset: Other · Output Directory: public · Build Command: пусто"
echo "  Environment Variables: AUTH_SECRET, ADMIN_USER, ADMIN_PASS → Deploy"
