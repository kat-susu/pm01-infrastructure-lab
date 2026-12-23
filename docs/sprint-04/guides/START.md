# Переход на четвёртый спринт

Git сохраняет файлы. База данных остаётся в томе Docker. Для работы с копиями используйте терминал Bash в Codespaces из корня проекта, где лежит compose.yaml. Команды выполняйте по одной. Если получили ошибку, остановитесь на этом шаге.

Если вы уже создали sprint-04/base, откройте её и переходите к разделу «Получите материалы». Сначала сохраните незавершённые изменения в своей ветке.

## Сохраните третий спринт

Откройте личную sprint-03/base. Проверьте владельца origin и список изменений. Если ветки нет локально, но есть origin/sprint-03/base, используйте git switch --track origin/sprint-03/base. Если нет обеих, согласуйте с преподавателем рабочую основу. Не имитируйте выполненные задания.

```bash
git remote -v
git fetch origin
git branch -av
git status --short
git branch --show-current
git ls-files -- .env
```

Если видите .env, несохранённые изменения или другую ветку, остановитесь. Только после проверки отправьте базу.

```bash
git push -u origin sprint-03/base
```

При наличии правок сначала сохраните проверенные файлы в своей ветке. Убедитесь, что git ls-files -- .env ничего не выводит. При обнаружении секрета прекратите публикацию и сообщите преподавателю.

## Создайте личную ветку


```bash
git status --short
git switch main
git pull --ff-only origin main
git merge --ff-only sprint-03/base
git push origin main
git switch -c sprint-04/base
git push -u origin sprint-04/base
```

--ff-only допускает переход, когда история идёт по одной линии. При расхождении покажите преподавателю git log --oneline --graph --all -12. Не используйте принудительную отправку. main и sprint-03/base сохраняются. Если sprint-04/base уже есть, перейдите в неё командой git switch sprint-04/base и проверьте историю вместо повторного создания.

## Получите материалы

Если docs/sprint-04/README.md уже есть, этот шаг пропустите. Иначе скачайте выданный pm01-s4-student.patch в домашний каталог Codespace. Для этого можно загрузить файл через Explorer и переместить его из корня проекта командой mv pm01-s4-student.patch "$HOME/". Содержимое студенческого патча ограничено новой документацией.

```bash
git apply --check "$HOME/pm01-s4-student.patch"
git apply "$HOME/pm01-s4-student.patch"
git add docs/sprint-04
git diff --cached --name-only
git commit -m "Add sprint 04 materials"
git push
```

Проверьте список перед коммитом. Результат S4-01 сохраните следующим отдельным коммитом. Командная ветка создаётся позже в новом Codespace от отправленной sprint-04/base первого участника. В main её не сливаем.
