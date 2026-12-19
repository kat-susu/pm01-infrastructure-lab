# Вариант
Компания, вариант, код: TechStore / Магазин №4, вариант 1.4 (TS-14)

# Состояние стенда
Дата, среда: 19.12.2026, ветка `sprint-03/base`, каталог `/workspaces/_pm01-infrastructure-lab_`

Сервисы (вывод docker compose ps):
- `pm01-lab-app-1` (`app`, `pm01-lab-app`) - `Up About a minute`, порт `3000/tcp`
- `pm01-lab-db-1` (`db`, `postgres:16-alpine`) - `Up 5 minutes (healthy)`, порт `5432/tcp`
- `pm01-lab-nginx-1` (`nginx`, `nginx:stable-alpine`) - `Up 5 minutes`, проброс `127.0.0.1:8080->80/tcp`

Память / диск / порты (вывод и по одному факту):
- Память (`free -h`): доступно `5.3Gi` из `7.8Gi` (`2.5Gi` занято, swap `0B`).
- Диск (`df -h`): `/workspaces` (`/dev/loop4`) и `/` (`overlay`) использованы на `15%` (`4.4G` из `32G`, свободно `26G`); `/vscode` (`/dev/root`) использован на `52%` (`15G` из `29G`, свободно `15G`); `/tmp` (`/dev/sda1`) использован на `5%` (`2.1G` из `44G`, свободно `40G`).
- Порты: проброс `127.0.0.1:8080->80/tcp` показан в `docker compose ps` для `nginx`

# HTTP-проверки
Метод, путь, статус и существенный ответ двух запросов:
- `GET http://127.0.0.1:8080/api/health` -> `200 OK` (132 ms, 63 B): `{"status": "ok", "database": "connected", "service": "pm01-tickets"}`
- `GET http://127.0.0.1:8080/api/s3-check-TS-14` -> `404 Not Found` (137 ms, 73 B): `{"error": "Маршрут не найден", "path": "/api/s3-check-TS-14"}`

Назначение SELECT 1 и запроса tickets:
- `GET /api/health` выполняет `await pool.query('SELECT 1')` - минимальную проверку живости соединения с PostgreSQL без чтения данных.
- `GET /api/tickets` выполняет `SELECT * FROM tickets WHERE company=$1 AND variant=$2 ORDER BY id DESC LIMIT 50` - реальное чтение записей заявок для `TechStore` и варианта `1.4`.

| Состояние db | Подтверждение | Health | Tickets |
|---|---|---|---|
| Работает | `docker compose ps`: `pm01-lab-db-1` `Up .. minutes (healthy)` | `200 OK`, `{"status":"ok","database":"connected","service":"pm01-tickets"}` | `200 OK` |
| Остановлена | `docker compose stop db`, `docker compose ps -a`: `pm01-lab-db-1` `Exited (0)` | `502 Bad Gateway` | `502 Bad Gateway` |
| Восстановлена | `docker compose up -d db`, `docker compose ps -a`: `pm01-lab-db-1` `Up .. minutes (healthy)` | `200 OK`, `{"status":"ok","database":"connected","service":"pm01-tickets"}` | `200 OK` |

При остановке `db` `/api/health` и `/api/tickets` не возвращают `200 OK` с `database: "connected"`, однако в данном стенде при падении БД запрос до клиента доходит как `502 Bad Gateway` от `nginx`, поэтому по одному статусу `502` без `docker compose ps -a` и логов нельзя отличить отказ БД от проблемы `app`.

# Журналы
Две фактические строки с временем, путём и статусом:
- `nginx-1 | 172.18.0.1 - - [19/Dec/2026:14:06:12 +0000] "GET /api/health HTTP/1.1" 200 74 "-" "insomnia/13.5.0" "-"`
- `nginx-1 | 172.18.0.1 - - [19/Dec/2026:14:06:31 +0000] "GET /api/s3-check-TS-14 HTTP/1.1" 404 84 "-" "insomnia/13.5.0" "-"`

Команда фильтра и объяснение grep -F и |:
`docker compose logs --since 15m nginx 2>&1 | grep -F "/api/s3-check-TS-14"`
- `2>&1` объединяет `stderr` с `stdout`, чтобы ошибки/служебные сообщения не потерялись при фильтрации.
- `|` передаёт вывод левой команды на `stdin` правой.
- `grep -F` ищет подстроку, не трактуя символы вроде `/` или `.` как регулярное выражение.

Ожидаемый 404 на /api/s3-check-TS-14 не доказывает атаку: запрос выполнен осознанно для проверки маршрутизации, а единичный 404 без сканирования и аномальной частоты не является инцидентом безопасности.

# Анализ PCAP
- Файл, фильтры: `sprint-03/examples/wireshark/http-demo.pcapng`, фильтры `tcp` и `http` (поток `tcp.stream eq 0`).
- Клиент: `192.0.2.10` (порт `51000`), сервер: `192.0.2.20` (порт `80`).
- Обмен: `GET /demo HTTP/1.1` -> `200 OK` (`text/plain`, `Content-Length: 6`).

Что видно в Follow TCP Stream: полный незашифрованный диалог поверх TCP - запрос `GET /demo HTTP/1.1` (`Host: 192.0.2.20`, `Connection: close`) и ответ `HTTP/1.1 200 OK` с заголовками и телом `Hello`.

# Вывод
Что исправно, что требует внимания:
- Исправно: стенд `app`/`db`/`nginx` запускается и восстанавливается без потери данных, порт `127.0.0.1:8080` не выставлен наружу, `/api/health` и `/api/tickets` отражают доступность БД и возвращают данные по `TS-14`, логи `nginx` совпадают с запросами.
- Требует внимания: при остановке `db` `app` не отдаёт явный JSON-статус зависимости (наблюдается `502 Bad Gateway` от `nginx`), поэтому по одному статусу без `docker compose ps -a` и логов нельзя отличить отказ БД от проблемы с `app`.