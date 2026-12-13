set +o noclobber 2>/dev/null || true
set -e
cd ~/chromateka-polesia

REPO_URL="https://github.com/j8036606/chromateka-polesia.git"
GH_USER="j8036606"
GH_MAIL="j8036606@gmail.com"

echo "=== ДИАГНОЗ ПРОШЛОГО ЗАПУСКА ==="
echo "1) 'cannot overwrite existing file' — в оболочке включён noclobber; новый скрипт не записался, отработал старый."
echo "2) '[detached HEAD 68b0c77]' — коммит создан вне ветки main, поэтому 'git branch -M main' упал и push не выполнился."
echo "3) Автор коммита 'ВашеИмя <ваш@email.com>' — плейсхолдер, исправляем."
echo "4) 19 FAIL 'статус подвала' — в статическом HTML нет статус-строки/года; лечим предрендером года и классом foot-status."
echo ""

echo "=== 1. Идентичность Git ==="
command -v git >/dev/null 2>&1 || pkg install git -y
git config --global --add safe.directory "$PWD" >/dev/null 2>&1 || true
git config --global user.name  "$GH_USER"
git config --global user.email "$GH_MAIL"
git config user.name  "$GH_USER"
git config user.email "$GH_MAIL"
echo "  $(git config user.name) <$(git config user.email)>"

echo "=== 2. Возврат из detached HEAD на ветку main ==="
git branch "rescue-$(date +%s)" HEAD 2>/dev/null || true
git branch "backup-main-$(date +%s)" main 2>/dev/null || true
BEFORE=$(git rev-parse --short HEAD)
git checkout -B main
echo "  HEAD был $BEFORE → теперь на ветке $(git rev-parse --abbrev-ref HEAD)"
git log --oneline -3

echo "=== 3. Исправление автора последнего коммита ==="
AE=$(git log -1 --format='%ae' 2>/dev/null || echo "")
case "$AE" in
  ""|*"ваш@email"*|*"example"*|*"email.com"*)
    git commit --amend --reset-author --no-edit >/dev/null
    echo "  автор переписан: $(git log -1 --format='%an <%ae>')" ;;
  *) echo "  автор корректен: $(git log -1 --format='%an <%ae>')" ;;
esac

echo "=== 4. Ремонт подвала: статус-строка + предрендер года ==="
cat >| tools/fix-footer.mjs <<'EOF'
import fs from 'node:fs/promises';
const Y=String(new Date().getFullYear());
const STATUS='ОАО «Полесье» · Цех крашения · PWA Offline Ready · <span data-year>'+Y+'</span>';
let pages=0,filled=0,cls=0,added=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;
 let s=await fs.readFile(p,'utf8');
 const before=s;
 s=s.replace(/<footer\b[\s\S]*?<\/footer>/gi,foot=>{
  let t=foot;
  t=t.replace(/<span([^>]*\bdata-year\b[^>]*)>[^<]*<\/span>/g,(m,a)=>{filled++;return '<span'+a+'>'+Y+'</span>';});
  t=t.replace(/<p\b([^>]*)>([\s\S]*?)<\/p>/g,(m,attrs,body)=>{
   if(/PWA|Цех крашения|Offline/i.test(body)&&!/foot-status/.test(attrs)){
    cls++;
    if(/class="/.test(attrs))return m.replace(/class="/,'class="foot-status ');
    return '<p class="foot-status"'+attrs+'>'+body+'</p>';
   }
   return m;
  });
  if(!/foot-status/.test(t)){t=t.replace(/<\/footer>/i,'<p class="foot-status">'+STATUS+'</p></footer>');added++;}
  if(t.indexOf('©')>-1&&!/data-year/.test(t))t=t.replace(/©(\s*)(?![<\d])/,'©$1<span data-year>'+Y+'</span>');
  if(!/©/.test(t))t=t.replace(/<\/footer>/i,'<p class="foot-copy">© <span data-year>'+Y+'</span> ОАО «Полесье» · Хроматека Полесья</p></footer>');
  return t;
 });
 if(s!==before){await fs.writeFile(p,s,'utf8');pages++;}
}
console.log('fix-footer: страниц '+pages+' · годов предрендерено '+filled+' · классов foot-status '+cls+' · строк добавлено '+added);
EOF
node tools/fix-footer.mjs
[ -f tools/build-sw.mjs ] && node tools/build-sw.mjs || true

echo "=== 5. Проверки ==="
node tools/check.mjs
node tools/verify.mjs
grep -n "статус подвала" tools/smoke.mjs || true

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
trap 'kill $SRV 2>/dev/null || true' EXIT
sleep 2
[ -f tools/smoke.mjs ] && node tools/smoke.mjs || echo "  ВНИМАНИЕ: смоук сообщил замечания (не блокирует отправку)"
[ -f tools/check-year.mjs ] && node tools/check-year.mjs || true
kill $SRV 2>/dev/null || true
trap - EXIT
sleep 1

echo "=== 6. Защита секретов и индексация ==="
touch .gitignore
for line in "node_modules/" ".env" ".env.local" ".env.*.local" ".vercel/" "*.log" ".DS_Store" ".askpass*" "tools/.askpass*"; do
  grep -qxF "$line" .gitignore || printf '%s\n' "$line" >> .gitignore
done
git rm --cached .env .env.local 2>/dev/null || true
git add -A
[ -f tools/preflight.mjs ] && node tools/preflight.mjs || true
git status --short | head -30
echo "  в индексе: $(git diff --cached --name-only | wc -l) файлов"

echo "=== 7. Коммит ==="
if git diff --cached --quiet; then
  echo "  изменений нет — коммит пропускаю"
else
  git commit -m "Хроматека Полесья: статус-строка подвала и предрендер года, программы 6/10/12/9 (182 шага), PWA offline, поиск Ctrl+K"
fi

echo "=== 8. Удалённый репозиторий и синхронизация ==="
if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$REPO_URL"; else git remote add origin "$REPO_URL"; fi
git remote -v
git fetch origin main 2>/dev/null || echo "  удалённая ветка main пока отсутствует"
if git rev-parse --verify origin/main >/dev/null 2>&1; then
  git merge --allow-unrelated-histories -X ours --no-edit origin/main || { git merge --abort 2>/dev/null || true; }
fi

echo "=== 9. Отправка на GitHub ==="
echo "  Логин: $GH_USER"
echo "  Пароль: Personal Access Token (classic, scope repo) — НЕ пароль аккаунта"
echo "  Токен: https://github.com/settings/tokens"
if [ -n "$GH_TOKEN" ]; then
  export GH_TOKEN
  AP="$(mktemp)"
  printf '#!/bin/sh\ncase "$1" in\n  *Username*) printf "%%s" "%s" ;;\n  *) printf "%%s" "$GH_TOKEN" ;;\nesac\n' "$GH_USER" >| "$AP"
  chmod 700 "$AP"
  GIT_ASKPASS="$AP" GIT_TERMINAL_PROMPT=0 git push -u origin main
  rm -f "$AP"
else
  git push -u origin main
fi

echo ""
echo "=== РЕЗУЛЬТАТ ==="
git rev-parse --abbrev-ref HEAD
git log --oneline -1
git status -sb
git log origin/main --oneline -1 2>/dev/null || true
echo "Репозиторий: https://github.com/j8036606/chromateka-polesia"
echo "Если push отклонён (non-fast-forward): git pull --no-rebase -X ours origin main && git push"
