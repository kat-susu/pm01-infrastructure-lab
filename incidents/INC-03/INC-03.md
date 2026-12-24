# INC-03 - Общий отчёт (TechStore)

**Компания:** TechStore / Магазин №4
**Вариант:** вариант 1.4 (TS-14)
**Дата:** 23.12.2026

- Где хранится чистая копия: экземпляр хранится в `/home/vscode/INC-03-trusted/`
- ID из `$trusted/commit.txt`: `19d2d1795e358ba8631afbae2b9ffd5f98936481`
- Сверка с выбранным вариантом: проверен состав `$trusted` (`ls -la "$trusted"`), сверены контрольные суммы рабочего дерева по эталону (`sha256sum -c "$trusted/checksums.sha256"`), выполнено сравнение списков (`diff -u "$trusted/checksums.sha256" checksums.sha256`) и после восстановления дополнительно сверены файлы `nginx/default.conf` и `app/server.mjs` через `diff -u`

## 1. HTTP при работающей БД
| Метод и путь | До: время, статус, существенный ответ | После: время, статус, существенный ответ |
|---|---|---|
| GET /api/health | `889 ms`, `200 OK`, `{"status": "ok", "database": "connected", "service": "pm01-tickets"}` | `765 ms`, `200 OK`, `{"status": "ok", "database": "connected", "service": "pm01-tickets"}` |
| GET /api/tickets | `975 ms`, `200 OK`, `count: 3`, тикеты `TechStore` / `1.4` / `TS-14` | `396 ms`, `200 OK`, `count: 3`, тикеты `TechStore` / `1.4` / `TS-14` |
| GET /s3-audit/ | `379 ms`, `200 OK`, `Index of /s3-audit/` | `263 ms`, `403 Forbidden` |
| GET /s3-audit/sample.txt | `118 ms`, `200 OK`, `Synthetic training document. No confidential data.` | `232 ms`, `200 OK`, `Synthetic training document. No confidential data.` |

## 2. Независимая диагностика БД
| Этап | Состояние db и подтверждение | Health | Tickets |
|---|---|---|---|
| До, доступна | `Up (healthy)` (`pm01-lab-db-1`, `postgres:16-alpine`, `5432/tcp`) | `200 OK` (`889 ms`, `database: "connected"`) | `200 OK` (`975 ms`, `count: 3`) |
| До, остановлена | `Exited (0)` после `docker compose stop db` | `200 OK` (`156 ms`, `database: "connected"`) | `500 Internal Server Error` (`304 ms`, `{"error": "Ошибка сервера"}`) |
| До, восстановлена | `Up (healthy)` после `docker compose up -d db` | `200 OK` | `200 OK` |
| После, доступна | `Up (healthy)` (`pm01-lab-db-1`, `5432/tcp`) | `200 OK` (`765 ms`, `database: "connected"`) | `200 OK` (`396 ms`, `count: 3`) |
| После, остановлена | `Exited (0)` после `docker compose stop db` | `502 Bad Gateway` (`198 ms`) | `502 Bad Gateway` (`3.32 s`) |
| После, восстановлена | `Up (healthy)` (`pm01-lab-db-1`, `5432/tcp`) | `200 OK` (`241 ms`, `database: "connected"`) | `200 OK` (`383 ms`, `count: 3`) |

HTTP-запросы после возврата к рабочему состоянию при доступной БД возвращают ожидаемые статусы (`200` для `/api/health`, `/api/tickets` и `/s3-audit/sample.txt`; `403 Forbidden` для `/s3-audit/` вместо прежнего `200` со списком файлов). При остановленной БД поведение изменилось: в «сломанном» состоянии проверка БД (`SELECT 1`) в `app/server.mjs` была удалена, поэтому `/api/health` возвращал `200`, а `/api/tickets` - `500`. После восстановления эталонного состояния из `$trusted` проверка `SELECT 1` вернулась, и при недоступной БД оба эндпоинта (`/api/health` и `/api/tickets`) возвращают ошибку `502`.

## 3. Журнал
- Команды поиска: `docker compose logs --since 15m nginx`
- Положительный контроль: запросы `GET /api/health` и `GET /api/tickets` фиксируются в access-логе (`200`), при обращении к каталогу `/s3-audit/` после исправления в error-логе появляется запись `directory index of "/usr/share/nginx/html/s3-audit/" is forbidden`
- Фактические записи или их отсутствие (до): `172.18.0.1 - - [23/Dec/2026:13:39:57 +0000] "GET /api/health HTTP/1.1" 200 74 "-" "insomnia/13.5.0"`, `172.18.0.1 - - [23/Dec/2026:13:41:03 +0000] "GET /api/tickets HTTP/1.1" 200 740 "-" "insomnia/13.5.0"`; ошибок запрета `/s3-audit/` не было
- Фактические записи или их отсутствие (после):
  - При работающей БД: `GET /s3-audit/` -> `403 153` (`[error] directory index of "/usr/share/nginx/html/s3-audit/" is forbidden`), `GET /api/health` -> `200 74`, `GET /api/tickets` -> `200 740`, `GET /s3-audit/sample.txt` -> `200 51`
  - При остановленной БД: `GET /s3-audit/` -> `403 153` (`[error] directory index ... is forbidden`), `GET /api/health` -> `500 50`, `GET /api/tickets` -> `500 50`, `GET /s3-audit/sample.txt` -> `200 51`

## 4. Целостность
- Проверки по локальному и исходному спискам до (вывод):
  - `sha256sum -c checksums.sha256`: `nginx/default.conf: OK`, `compose.yaml: OK`, `app/server.mjs: OK`
  - `sha256sum -c "$trusted/checksums.sha256"`: `nginx/default.conf: FAILED`, `compose.yaml: OK`, `app/server.mjs: FAILED`, `sha256sum: WARNING: 2 computed checksums did NOT match`
- Проверки по локальному и исходному спискам после (вывод):
  - `sha256sum -c checksums.sha256`: `nginx/default.conf: OK`, `compose.yaml: OK`, `app/server.mjs: OK`
  - `sha256sum -c "$trusted/checksums.sha256"`: `nginx/default.conf: OK`, `compose.yaml: OK`, `app/server.mjs: OK`
- Сравнение списков: до восстановления `diff -u "$trusted/checksums.sha256" checksums.sha256` выявил расхождения по `nginx/default.conf` (`534d26536042448b96a5cc46b81ac2bb266e06806803204397123deb7b349a43` vs `4c08bdf457f6b3fbcf84558eb5acb86549f1bb2debd15566f3670b6d4ce19f6b`) и `app/server.mjs` (`abeac1174e051ae7d4737973384922e89d0a4548ff854c53e7bed8107dddd5a` vs `ae1686c93eda8a6c5176930d7a84765c933dedd154eb4bf173e182c1b22cf306`), `compose.yaml` совпадал; после восстановления `diff -u` пуст
- Сравнение версий файлов: после восстановления `diff -u "$trusted/nginx/default.conf" nginx/default.conf` и `diff -u "$trusted/app/server.mjs" app/server.mjs` расхождений не выявили
- Подтверждённый источник: `/home/vscode/INC-03-trusted/`

## 5. Причины, последствия и восстановление
- Выявленные расхождения и их связь с наблюдениями: локальный список `checksums.sha256` был изменён вместе с `nginx/default.conf` и `app/server.mjs`, из-за чего локальная проверка проходила, но эталонная сверка фиксировала 2 несовпадения. В конфигурации до восстановления отображается список файлов в каталоге `/s3-audit/` (`200 Index of /s3-audit/`), а при остановке `db` возвращало `502 Bad Gateway` вместо ответа приложения `500 Internal Server Error` (`{"error": "Ошибка сервера"}`).
- Согласованные изменения, diff, nginx -t, node --check, применение настроек, пересборка app:
  - Копирование эталонных файлов из `$trusted`: `nginx/default.conf`, `app/server.mjs`, `checksums.sha256`
  - Проверка конфигурации Nginx: `docker compose exec nginx nginx -t` -> синтаксис и тест успешны
  - Проверка синтаксиса приложения: `node --check app/server.mjs`
  - Пересборка и перезапуск сервиса приложения: `docker compose up -d --build --no-deps app`
  - Перезагрузка Nginx: `docker compose exec nginx nginx -s reload`
- Итоговые проверки и состояние БД/данных: контейнеры `pm01-lab-app-1`, `pm01-lab-nginx-1` и `pm01-lab-db-1` (`healthy`) работают, целостность по локальному и эталонному спискам подтверждена, доступ к `/s3-audit/` закрыт (`403`), прямой доступ к `/s3-audit/sample.txt` сохранён (`200`), данные тикетов не повреждены.
