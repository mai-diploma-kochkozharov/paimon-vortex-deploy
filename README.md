# Vortex в Apache Paimon · локальное демо

[Пример на Flink SQL](sql/smoke.sql) создаёт таблицу Paimon с параметром `'file.format' = 'vortex'`, записывает три строки в MinIO и выбирает две из них по дате.

## Запуск

Понадобятся Git с SSH-доступом к GitHub, Make и запущенный Docker с Buildx и Compose v2 с поддержкой `--wait`. Первая сборка компилирует нативную библиотеку Vortex и Java-модули Paimon.

```bash
git clone --recurse-submodules git@github.com:mai-diploma-kochkozharov/paimon-vortex-deploy.git
cd paimon-vortex-deploy
make compose-up
./run-sql.sh sql/smoke.sql
```

## Результат

Запрос с фильтром `event_day = DATE '2026-04-26'` вернёт две строки. В [панели Flink](http://localhost:8081) появятся два завершённых задания — запись и чтение.

```text
+---------+--------+
| user_id | amount |
+---------+--------+
|       2 |     20 |
|       3 |     30 |
+---------+--------+
2 rows in set
```

Остановить стенд с сохранением данных можно командой `docker compose down`. Для повторного запуска с чистой таблицей выполните `make compose-down` перед `make compose-up`. **Это удалит все данные MinIO в томе этого стенда.**

[Код модуля](https://github.com/mai-diploma-kochkozharov/paimon/tree/vortex-on-1.4.0-rc1/paimon-vortex) · [Результаты нагрузочных тестов](https://github.com/mai-diploma-kochkozharov/paimon-benchmark-results#readme)
