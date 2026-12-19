# Спринт 03 · Эксплуатация инфраструктуры

**Если впервые видите этот стенд.** Начните с перехода по инструкции ниже. Затем откройте [первый осмотр](guides/MONITORING.md): вы проверите, запущен ли процесс. Через [клиент API](guides/API_DIAGNOSTICS.md) узнайте, какой ответ видит пользователь, и найдите этот запрос в [журнале](guides/LOGS.md). [Wireshark](guides/WIRESHARK.md) покажет отдельный учебный обмен со стороны сети. По пути сохраняйте наблюдения в [шаблон](templates/REPORT.md).

Продолжаем личный стенд. На этом этапе важно не только запустить систему, но и проверить, что её состояние и средства контроля заслуживают доверия.

## Переход
Сначала откройте [инструкцию перехода](guides/START.md). Комплект преподавателя: [патч и PDF](https://github.com/my-teaching/pm01-infrastructure-lab/tree/sprint-03/base/docs/sprint-03/update). В личной ветке результаты сохраняются в `work/sprint-03/ВАШ-КОД/`. Код найдите в [таблице вариантов](VARIANTS.md).

| Задача | Порядок изучения | Что сдаём |
|---|---|---|
| [S3-01](tasks/S3-01.md) | [Мониторинг](guides/MONITORING.md) → [журналы](guides/LOGS.md) → [Bash](guides/BASH.md) → [API](guides/API_DIAGNOSTICS.md) → [Wireshark](guides/WIRESHARK.md) | monitoring.md, два скриншота GUI, один Wireshark, коммит |
| [S3-02](tasks/S3-02.md) | [Пакеты](guides/PACKAGE_MANAGEMENT.md) → [CVE](guides/CVE_CVSS.md) → [Криптография](guides/CRYPTOGRAPHY.md) → [Целостность](guides/INTEGRITY.md) | maintenance.md, checksums.sha256, коммит |
| INC-03 | После двух задач преподаватель выдаёт отдельный приватный командный стенд и материалы | Общий incident-03.md, коммит исправления, личный вклад |

[Шаблоны отчётов](templates/REPORT.md). Примеры находятся в `sprint-03/examples/`, не являются готовыми решениями. Обязательные условия приведены целиком в задачах и карточках YouGile. База знаний — отдельный расширенный учебник. Python, cron, SIEM, JWT/OAuth не обязательны.
