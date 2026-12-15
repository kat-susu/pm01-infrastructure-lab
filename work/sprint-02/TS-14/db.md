**Вариант:** 1.4    
**Код:** TS-14  
**Компания:** TechStore / Магазин №4    
**Схема:** `s2_ts`

### Матрица доступа (`s2_ts.inventory`)

| Операция | `s2_reader` | `s2_editor` |
| :--- | :--- | :--- |
| `SELECT` | Разрешено | Разрешено |
| `INSERT` | Запрещено | Разрешено |
| `UPDATE` | Запрещено | Разрешено |
| `DELETE` | Запрещено | Запрещено |

## Выполненные команды и проверки

### 1. Окружение, API и `UNIT_CODE`
Проверка статуса сервисов, `/api/health` и переменной `UNIT_CODE`

```bash
docker compose ps
curl -i http://127.0.0.1:8080/api/health
docker compose exec -T app printenv UNIT_CODE
```

### 2. Подключение и проверка ролей/схем
Вход в `labdb` под `labuser`
```bash
docker compose exec db psql -U labuser -d labdb
```
Проверка БД, текущей роли, списка ролей (`NOLOGIN`, без суперправ) и схемы `s2_ts`
```sql
SELECT current_database(), session_user, current_user;
\conninfo
\du
\dn
```

### 3. Выдача прав на схему и таблицу
`USAGE` на схему `s2_ts`, `SELECT` для `s2_reader`, `SELECT, INSERT, UPDATE` для `s2_editor`, проверка через `\dp`.
```sql
GRANT USAGE ON SCHEMA s2_ts TO s2_editor, s2_reader;
GRANT SELECT ON s2_ts.inventory TO s2_reader;
GRANT SELECT, INSERT, UPDATE ON s2_ts.inventory TO s2_editor;
\dp s2_ts.inventory
```

### 4. Проверка роли `s2_reader`
`SET ROLE s2_reader` - `SELECT` - `RESET ROLE` - чтение разрешено
```sql
SET ROLE s2_reader;
SELECT * FROM s2_ts.inventory;
RESET ROLE;
```

`INSERT` для роли `s2_reader` - отказ
```sql
BEGIN;
SET LOCAL ROLE s2_reader;
INSERT INTO s2_ts.inventory (id, unit_code, sku, product, status)
VALUES (999, 'TS-14', 'SKU-999', 'Мышь', 'open');
ROLLBACK;
```

`UPDATE` для роли `s2_reader` - отказ
```sql
BEGIN;
SET LOCAL ROLE s2_reader;
UPDATE s2_ts.inventory SET status = 'closed' WHERE id = 1;
ROLLBACK;
```

`DELETE` для роли `s2_reader` - отказ
```sql
BEGIN;
SET LOCAL ROLE s2_reader;
DELETE FROM s2_ts.inventory WHERE id = 1;
ROLLBACK;
```

### 5. Проверка роли `s2_editor`
`SET ROLE s2_editor` - `SELECT` - `RESET ROLE` - чтение разрешено
```sql
SET ROLE s2_editor;
SELECT * FROM s2_ts.inventory;
RESET ROLE;
```

`INSERT` и `UPDATE` для роли `s2_editor` - разрешено, изменения отменены
```sql
BEGIN;
SET LOCAL ROLE s2_editor;
INSERT INTO s2_ts.inventory (id, unit_code, sku, product, status)
VALUES (999, 'TS-14', 'SKU-999', 'Мышь', 'open');
UPDATE s2_ts.inventory SET status = 'closed' WHERE id = 1;
ROLLBACK;
```

`DELETE` для роли `s2_editor` - отказ
```sql
BEGIN;
SET LOCAL ROLE s2_editor;
DELETE FROM s2_ts.inventory WHERE id = 1;
ROLLBACK;
```