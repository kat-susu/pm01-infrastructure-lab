**Вариант:** 1.4  
**Код:** TS-14  
**Компания:** TechStore / Магазин №4

### Этап проверки: исходно (до ACL)

| Субъект | Чтение файла | Запись файла | Вход в каталог |
| :--- | :--- | :--- | :--- |
| Оператор (`s2operator`, группа `s2readers`) | ожидаю чтение (`unit=TS-14`) / получила `unit=TS-14` | ожидаю отказ / отказ (режим `640`, владелец `root:s2readers`) | ожидаю вход / проход разрешён (`750`, группа `s2readers`) |
| Гость (`s2quest`, `others`) | ожидаю отказ / получила `Permission denied` | ожидаю отказ / отказ (режим `640`, `others` без прав) | ожидаю отказ / проход закрыт (режим `750`, `others` `---`) |

### Этап проверки: с ACL

| Субъект | Чтение файла | Запись файла | Вход в каталог |
| :--- | :--- | :--- | :--- |
| Оператор (`s2operator`, группа `s2readers`) | ожидаю чтение (`unit=TS-14`) / получила `unit=TS-14` | ожидаю отказ / отказ (режим `640`) | ожидаю вход / проход разрешён (`750`, группа `s2readers`) |
| Гость (`s2quest`, `user:s2quest`) | ожидаю чтение (`unit=TS-14`) / получила `unit=TS-14` | ожидаю отказ / отказ (ACL только `r--`) | ожидаю вход / проход разрешён |


## Выполненные команды

### 1. Проверка данных текущего пользователя (`whoami`, `id`, `groups`)
1. `whoami`
2. `id`
3. `groups`

### 2. Создание групп и пользователей (`groupadd`, `useradd -m -s /bin/bash`, `usermod -aG`)
1. `sudo groupadd s2readers`
2. `sudo useradd -m -s /bin/bash s2operator`
3. `sudo useradd -m -s /bin/bash s2quest`
4. `sudo usermod -aG s2readers s2operator`
5. `id s2operator` - проверка данных `s2operator`
6. `id s2quest` - проверка данных `s2quest`
7. `getent group s2readers` - проверка данных группы `s2readers`

### 3. Проверка от имени другого пользователя (`sudo -u`)
1. `sudo sudo -u s2operator id`
2. `sudo sudo -u s2quest id`
3. `sudo sudo -u s2operator whoami`

### 4. Создание каталога и файла с настройкой владельцев и базовых прав доступа (`mkdir -p`, `chown`, `chmod`)
1. `sudo mkdir -p /opt/pm01-s2`
2. `sudo chown root:s2readers /opt/pm01-s2`
3. `sudo chmod 750 /opt/pm01-s2`
4. `printf 'unit=TS-14\n' | sudo tee /opt/pm01-s2/status.txt`
5. `sudo chown root:s2readers /opt/pm01-s2/status.txt`
6. `sudo chmod 640 /opt/pm01-s2/status.txt`

### 5. Проверка базовых прав доступа к файлу от имени разных пользователей и просмотр атрибутов (`cat`, `ls -ld`, `ls -l`)
1. `sudo sudo -u s2operator cat /opt/pm01-s2/status.txt`
2. `sudo sudo -u s2quest cat /opt/pm01-s2/status.txt`
3. `ls -ld /opt/pm01-s2`
4. `sudo ls -l /opt/pm01-s2/status.txt`

### 6. Установка `acl`, выдача и проверка расширенных прав доступа (`apt-get`, `setfacl -m`, `getfacl`)
1. `sudo apt-get update`
2. `sudo apt-get install -y acl`
3. `sudo setfacl -m u:s2quest:--x /opt/pm01-s2`
4. `sudo setfacl -m u:s2quest:r-- /opt/pm01-s2/status.txt`
5. `sudo getfacl /opt/pm01-s2/status.txt`
6. `sudo -u s2quest cat /opt/pm01-s2/status.txt`

### 7. Отзыв расширенных прав доступа и проверка закрытия доступа (`setfacl -x`)
1. `sudo setfacl -x u:s2quest /opt/pm01-s2/status.txt`
2. `sudo setfacl -x u:s2quest /opt/pm01-s2`
3. `sudo sudo -u s2quest cat /opt/pm01-s2/status.txt`
4. `sudo getfacl /opt/pm01-s2/status.txt`