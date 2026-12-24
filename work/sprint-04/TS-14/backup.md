# S4-01. Резервное копирование

Компания, вариант, код и ветка - TechStore, вариант 1.4 / TS-14, ветка `sprint-04/base`

## 1. Стенд и контрольная заявка

- **Запущенные службы (`docker compose ps`):**
   `app` (`pm01-lab-app-1`) - `Up`, порт `3000/tcp`
   `db` (`pm01-lab-db-1`) - `Up (healthy)`, порт `5432/tcp`
   `nginx` (`pm01-lab-nginx-1`) - `Up`, проброс `127.0.0.1:8080->80/tcp`
- **Ответ `GET /api/info`:** `{"company":"TechStore","variant":"1.4","unit_code":"TS-14","unit_name":"Магазин №4"}`
- **Ответ `GET /api/health`:** `{"status":"ok","database":"connected","service":"pm01-tickets"}`
- **Контрольная заявка в `GET /api/tickets`:** `id="1"`, `unit_code="TS-14"`, `title="Backup test TS-14"`, `status="open"`
- **Контрольная заявка в PostgreSQL (`labdb`, `public.tickets`):** `1 | TS-14 | Backup test TS-14 | open`

## 2. Время UTC и состав копий

- **Время начала копирования:** `2026-12-23 21:55:37 UTC`
- **Каталог вне Git:** `/home/vscode/pm04.GyiNTQ`
- **Дамп БД:** `labdb.dump` (`pg_dump -Fc`), код выхода `0`
- **Архив настроек:** `config.tar.gz` (`tar -czf`), включает `compose.yaml` и `nginx/default.conf`

## 3. Проверка содержимого

- **Строка из `pg_restore -l`:**
  `3464; 0 16386 TABLE DATA public tickets labuser`
- **Перечень `tar -tzf`:**
  `compose.yaml`
  `nginx/default.conf`
- **Сравнение извлечённых файлов (`diff`):** расхождений нет (вывод пустой для `compose.yaml` и `nginx/default.conf`)
## 4. SHA-256 и вывод

```text
labdb.dump: OK
config.tar.gz: OK
```

- **Что подтверждают строки `OK`:** оба файла не изменились и не повредились относительно эталонного списка `checksums.sha256` с момента создания копий.
- **Что можно узнать только после пробного восстановления:** контрольная сумма показывает только то, что файл не изменился и не повредился по байтам, но не гарантирует, что он рабочий. Пробное восстановление проверяет, что дамп реально загружается в базу без ошибок, а сверка SQL и API после него показывает, что нужные заявки и поля на месте.