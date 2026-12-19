# INC-02 · Общий отчёт (TechStore)

## 1. Компания, варианты, дата
**Компания:** TechStore / Магазин №4
**Вариант:** вариант 1.4 (TS-14)
**Дата:** 19.12.2026


## 2. Обращение: время, ожидаемая политика, фактическое поведение

-   **Дата и время фиксации по проверкам API:** `Thu, 17 Dec 2026` (`09:47:13 GMT` - `/api/health`, `09:47:19 GMT` - `/api/info`)
-   **Ожидаемая политика доступа для `s2_ts.inventory`:**
  -   `s2_reader` - только чтение (`SELECT`); операции `INSERT`, `UPDATE`, `DELETE` должны быть запрещены.
  -   `s2_editor` - чтение и изменение записей (`SELECT`, `INSERT`, `UPDATE`); `DELETE` запрещён.
-   **Фактическое поведение до исправления:** Роль `s2_reader` могла выполнить `INSERT` в таблицу `s2_ts.inventory`, что нарушает политику доступа.


## 3. Масштаб и исходные проверки (до изменения)

-   **Контейнеры и доступность стенда:**
  -   `docker compose ps`: `pm01-lab-app-1` (`Up`), `pm01-lab-db-1` (`Up`), `pm01-lab-nginx-1` (`Up`).
  -   `curl -i http://127.0.0.1:8080/api/health` -> `200 OK`.
  -   `curl -i http://127.0.0.1:8080/api/info` -> `200 OK`.
-   **База данных:** подключено к `labdb` от `labuser` (`Superuser, Create role, Create DB, Replication, Bypass RLS`); роли `s2_editor` и `s2_reader` имеют атрибут `Cannot login`.
-   **Исходная матрица привилегий (`\dp s2_ts.inventory`):**
  -   `labuser=arwdDxt/labuser`
  -   `s2_reader=ar/labuser` (присутствует флаг `a` - `INSERT`)
  -   `s2_editor=arw/labuser`


## 4. Гипотезы, команды, факты и выводы

| Гипотеза | Команда / проверка | Факт / наблюдение | Вывод |
| :--- | :--- | :--- | :--- |
| Недоступны сервисы стенда или БД | `docker compose ps`, `curl -i .../api/health`, `curl -i .../api/info` | Все контейнеры `Up`, статус `200 OK` у `.../api/health` и `.../api/info` | Опровергнуто |
| У `s2_reader` есть возможность `UPDATE` / `DELETE` | `UPDATE ...`, `DELETE ...` под `s2_reader` | `ERROR: permission denied for table inventory` для обоих | Опровергнуто |
| Роль `s2_reader` имеет лишнее право на запись (`INSERT`) | `BEGIN; SET ROLE s2_reader; INSERT INTO s2_ts.inventory ...; ROLLBACK;` | `INSERT 0 1` | Подтверждено (нарушение политики) |
| Права `s2_editor` нарушены | `SELECT..`, `INSERT..`, `UPDATE..`, `DELETE..` под `s2_editor` | `SELECT`, `INSERT`, `UPDATE` - разрешены; `DELETE` - `permission denied` | Опровергнуто |


## 5. Установленная причина и её доказательство

-   **Причина:** Роли `s2_reader` было выдано разрешение `INSERT`, что позволяло добавлять записи в `s2_ts.inventory`.
-   **Доказательство:** Вывод `\dp s2_ts.inventory` (флаг `a` в ACL `s2_reader=ar/labuser`) до исправления и успешное выполнение `INSERT 0 1` под ролью `s2_reader`.


## 6. Минимальное исправление и обоснование

-   **Выполненное действие:** `REVOKE INSERT ON s2_ts.inventory FROM s2_reader;`
-   **Обоснование минимальности:** Изменение затрагивает лишнее право (`INSERT`) у роли (`s2_reader`) на конкретной таблице (`s2_ts.inventory`). Остальное не было изменено.


## 7. Повторные проверки разрешения и отказа, API, итог

-   **Отказ (`s2_reader`):** `INSERT`, `UPDATE`, `DELETE` возвращают `ERROR: permission denied for table inventory`.
-   **Разрешение (`s2_reader`):** `SELECT * FROM s2_ts.inventory` возвращает значения.
-   **Проверка `s2_editor` и API:** `SELECT`, `INSERT`, `UPDATE` работают, `DELETE` запрещён; `docker compose ps` (сервисы подняты), `/api/health`, `/api/info` (`200 OK`).
-   **Итог:** Политика доступа для `s2_ts.inventory` восстановлена.


## 8. Рекомендации

-   Перед приёмкой изменений в БД смотреть список прав (`\dp`) и прогонять проверки ролей (что лишнее запрещено, а нужное работает, с откатом через `ROLLBACK`).