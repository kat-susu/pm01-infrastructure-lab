#!/usr/bin/env bash

url="${1:-http://127.0.0.1:8080/api/health}"

if ! http_code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 5 "$url"); then
    printf 'Ответ не получен от %s\n' "$url" >&2
    exit 1
fi

if [ "$http_code" -eq 200 ]; then
    printf '%s HTTP 200\n' "$url"
    exit 0
fi

printf 'Сервис %s вернул статус %s\n' "$url" "$http_code" >&2
exit 1