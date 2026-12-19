#!/usr/bin/env bash
# INC-02 — учебная подготовка нарушения доступа. Только отдельная среда.
set -euo pipefail
[[ "${1:-}" == --prepare ]] || { echo 'Использование: bash incidents/INC-02/incident_02.sh --prepare' >&2; exit 2; }
[[ -f compose.yaml && -f sprint-02/variants.json && -f .env ]] || { echo 'Запустите из корня личного стенда.' >&2; exit 2; }
[[ "$(git branch --show-current)" == sprint-02/incident-02 ]] || { echo 'Нужна ветка sprint-02/incident-02 отдельного Codespace.' >&2; exit 2; }
[[ -n "${CODESPACE_NAME:-}" ]] || { echo 'Нужен отдельный учебный Codespace.' >&2; exit 2; }
code=$(docker compose exec -T app printenv UNIT_CODE)
case "$code" in
 TS-11|TS-12|TS-13|TS-14) obj=s2_ts.inventory ;;
 LT-21|LT-22|LT-23|LT-24|LT-25) obj=s2_lt.shipments ;;
 SP-31|SP-32|SP-33|SP-34|SP-35) obj=s2_sp.work_orders ;;
 *) echo 'Неизвестный активный вариант.' >&2; exit 2 ;;
esac
schema=${obj%%.*}
# Проверка рабочей основы до изменения. Никаких секретов в выводе.
status=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 10 http://127.0.0.1:8080/api/health)
[[ "$status" == 200 ]] || { echo 'Сначала восстановите API health.' >&2; exit 2; }
# Имена схем/таблиц выбираются из закрытого списка. Вся операция атомарна.
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U labuser -d labdb <<SQL
BEGIN;
DO \$\$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='s2_reader' AND NOT rolsuper AND NOT rolcanlogin AND NOT rolcreaterole AND NOT rolcreatedb AND NOT rolbypassrls)
 OR NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='s2_editor' AND NOT rolsuper AND NOT rolcanlogin AND NOT rolcreaterole AND NOT rolcreatedb AND NOT rolbypassrls) THEN
   RAISE EXCEPTION 'Не готова базовая модель ролей';
 END IF;
 IF NOT EXISTS (SELECT 1 FROM $obj WHERE unit_code='$code') OR EXISTS (SELECT 1 FROM $obj WHERE unit_code<>'$code') THEN RAISE EXCEPTION 'Данные не соответствуют варианту'; END IF;
 IF NOT has_schema_privilege('s2_reader','$schema','USAGE') OR NOT has_schema_privilege('s2_editor','$schema','USAGE')
 OR NOT has_table_privilege('s2_reader','$obj','SELECT') OR has_table_privilege('s2_reader','$obj','INSERT') OR has_table_privilege('s2_reader','$obj','UPDATE') OR has_table_privilege('s2_reader','$obj','DELETE')
 OR NOT has_table_privilege('s2_editor','$obj','SELECT') OR NOT has_table_privilege('s2_editor','$obj','INSERT') OR NOT has_table_privilege('s2_editor','$obj','UPDATE') OR has_table_privilege('s2_editor','$obj','DELETE') THEN
   RAISE EXCEPTION 'Исходная политика не соответствует S2-02 (или сценарий уже запускался)';
 END IF;
END \$\$;
GRANT INSERT ON $obj TO s2_reader;
DO \$\$
BEGIN
 IF NOT has_table_privilege('s2_reader','$obj','INSERT') THEN RAISE EXCEPTION 'Симптом не воспроизведён'; END IF;
END \$\$;
COMMIT;
SQL
printf 'INC-02 подготовлен. Зафиксируйте фактическое нарушение политики до исправления.\n'
