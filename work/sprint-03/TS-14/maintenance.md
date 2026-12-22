# Версия и среда
**ОС и выпуск:** Ubuntu 24.04.5 LTS, `VERSION_ID="24.04"`, `VERSION_CODENAME=noble`.
- **Рабочее окружение:** `_pm01-infrastructure-lab_`, ветка `sprint-03/base`.
- **Установленный `curl` до обновления:** пакет `8.5.0-2ubuntu10.16` (`curl 8.5.0 (x86_64-pc-linux-gnu) libcurl/8.5.0 OpenSSL/3.0.13`, `Release-Date: 2023-12-06, security patched: 8.5.0-2ubuntu10.16`).
- **Кандидат на обновление:** `8.5.0-2ubuntu10.17`.
- **Установленный `curl` после обновления:** пакет `8.5.0-2ubuntu10.17` (`curl 8.5.0 (x86_64-pc-linux-gnu) libcurl/8.5.0 OpenSSL/3.0.13`, `Release-Date: 2023-12-06, security patched: 8.5.0-2ubuntu10.17`).

# CVE и применимость
- **ID:** `CVE-2026-111480`
- **Описание:** Уязвимость в библиотеке `libcurl` / утилите `curl`: при постановке передачи на паузу или снятии с паузы (`curl_easy_pause`) из функции обратного вызова записи (write callback) возникает обращение к освобождённой памяти в куче (heap use-after-free) и потенциально двойное освобождение.
- **Ссылка на запись дистрибутива:** https://ubuntu.com
- **CVSS и источник:** https://ubuntu.com/security/CVE-2026-111480 (присвоен приоритет **Medium**)
- **Статус исправления для выпуска и обоснование:** **Not affected (не затронут).**
  1. Уязвимость присутствует только в версиях с **8.7.0 по 8.23.0** включительно, тогда как в Ubuntu 24.04.5 LTS используется ветка **8.5.0**, в которой проблемный код не был добавлен.
  2. В официальном трекере безопасности Ubuntu выпуск `24.04 LTS` отмечен статусом `Not affected`.

# Обновление или симуляция
### Обновление списков пакетов (`sudo apt update`)

```text
Hit:1 http://ubuntu.com noble InRelease
Get:2 http://ubuntu.com noble-updates InRelease [126 kB]
Get:3 https://microsoft.com noble InRelease [3600 B]
Get:4 http://ubuntu.com noble-backports InRelease [126 kB]
Get:5 http://ubuntu.com noble-security InRelease [126 kB]
...
Fetched 8919 kB in 1s (7478 kB/s)
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
104 packages can be upgraded. Run 'apt list --upgradable' to see them.
```
### Проверка версии и источника пакета (`apt-cache policy curl`)

```text
curl:
    Installed: 8.5.0-2ubuntu10.16
    Candidate: 8.5.0-2ubuntu10.17
    Version table:
       8.5.0-2ubuntu10.17 500
          500 http://ubuntu.com noble-updates/main amd64 Packages
          500 http://ubuntu.com noble-security/main amd64 Packages
       8.5.0-2ubuntu10.16 100
          100 /var/lib/dpkg/status
       8.5.0-2ubuntu10 500
          500 http://ubuntu.com noble/main amd64 Packages
  ```
### Симуляция обновления (`apt-get -s`)

```text
NOTE: This is only a simulation!
      apt-get needs root privileges for real execution.
      Keep also in mind that locking is deactivated,
      so don't depend on the relevance to the real current situation!
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
...
```

### Выполнение обновления (`sudo apt-get install`)

```text
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
The following additional packages will be installed:
  libcurl3t64-gnutls libcurl4-openssl-dev libcurl4t64
Suggested packages:
  libcurl4-doc libidn-dev libkrb5-dev libldap2-dev librtmp-dev libssh2-1-dev
The following packages will be upgraded:
  curl libcurl3t64-gnutls libcurl4-openssl-dev libcurl4t64
4 upgraded, 0 newly installed, 0 to remove and 100 not upgraded.
Need to get 1354 kB of archives.
After this operation, 0 B of additional disk space will be used.
Do you want to continue? [Y/n] y
...
Fetched 1354 kB in 0s (12.1 MB/s)
(Reading database ... 24373 files and directories currently installed.)
```

- **Что сделано / обоснование:** Несмотря на то что конкретно от `CVE-2026-111480` система защищена (статус `Not affected`), в репозитории был доступен более свежий пакет `8.5.0-2ubuntu10.17`. Выполнено обновление `curl` и связанных библиотек `libcurl*` до актуального релиза дистрибутива (`8.5.0-2ubuntu10.17`) без затрагивания остальных пакетов системы.

# Проверка работоспособности
- **Версия после работ:**
  `dpkg-query -W curl` -> `curl 8.5.0-2ubuntu10.17`
  `curl --version` -> `curl 8.5.0 ... security patched: 8.5.0-2ubuntu10.17`
- **Состояние сервисов и health до обновления:**
  Контейнеры (`docker compose ps`):
    `pm01-lab-app-1` (`pm01-lab-app`) - `Up`, порт `3000/tcp`
    `pm01-lab-db-1` (`postgres:16-alpine`) - `Up`, порт `5432/tcp`
    `pm01-lab-nginx-1` (`nginx:stable-alpine`) - `Up `, порт `127.0.0.1:8080->80/tcp
  Проверка `curl -i --max-time 10 http://127.0.0.1:8080/api/health`: код ответа `200 OK`.
- **Состояние сервисов и health после обновления:**
  Контейнеры (`docker compose ps`):
    `pm01-lab-app-1` - `Up`
    `pm01-lab-db-1` - `Up`
    `pm01-lab-nginx-1` - `Up`
  Проверка `curl -i --max-time 10 http://127.0.0.1:8080/api/health`: код ответа `200 OK`. Работа стенда полностью сохранена.

# Контроль целостности
- **Три файла и вывод `sha256sum -c` из корня репозитория:**
  В рабочем каталоге `dir='work/sprint-03/TS-14'` зафиксированы контрольные суммы трёх ключевых файлов (`nginx/default.conf`, `compose.yaml`, `app/server.mjs`) в файл `$dir/checksums.sha256` и выполнена проверка из корня репозитория:

  ```text
  $ sha256sum nginx/default.conf compose.yaml app/server.mjs > "$dir/checksums.sha256"
  $ sha256sum -c "$dir/checksums.sha256"
  nginx/default.conf: OK
  compose.yaml: OK
  app/server.mjs: OK
  ```
- **Проверка по доверенному эталону:**
- **Источник эталона:** файл контрольных сумм `$dir/trusted.sha256` и исходный эталонный файл `$dir/original.txt` (из `sprint-03/examples/integrity/`).
- **Исходное OK (каталог `$t1`):** при копировании эталонного `original.txt` в `$t1/demo.txt` и проверке по `trusted.sha256` получено:

    ```text
    demo.txt: OK
    ```
- **Diff между эталоном и изменённым файлом (`changed.txt`):**
    ```diff
    --- sprint-03/examples/integrity/original.txt	2026-12-19 13:08:12.815058476 +0000
    +++ sprint-03/examples/integrity/changed.txt	2026-12-19 13:08:12.815058476 +0000
    @@ -1,2 +1,2 @@
     mode=training
    -limit=20
    +limit=30
    ```
- **FAILED при проверке изменённого файла (каталог `$t2`):** после подмены содержимого (`cp "$dir/changed.txt" "$t2/demo.txt"`) проверка по прежнему `trusted.sha256` выявляет расхождение хэша:
    ```text
    demo.txt: FAILED
    sha256sum: WARNING: 1 computed checksum did NOT match
    ```
- **OK по двум спискам:** статус `OK` по доверенному эталонному списку (`trusted.sha256` для неизменённого файла в `$t1`) и статус `OK` по локально снятому рабочему списку (`checksums.sha256` для трёх файлов проекта) подтверждают соответствие файлов своим базовым отпечаткам.
- **Почему локальное OK недостаточно:**
  Локально сгенерированный файл контрольных сумм (`checksums.sha256`) подтверждает лишь то, что файлы не изменились **с момента снятия хэша**, но не гарантирует их исходную подлинность. Если файл был модифицирован или скомпрометирован *до* генерации списка, локальная проверка всё равно покажет `OK`. Для надёжного контроля целостности эталонные хэши должны храниться отдельно в защищённом/неизменяемом хранилище или заверяться криптографической подписью.
