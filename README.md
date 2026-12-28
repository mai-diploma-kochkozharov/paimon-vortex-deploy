# Vortex в Apache Paimon · локальное демо

[Пример на Flink SQL](sql/smoke.sql) создаёт таблицу Paimon с параметром `'file.format' = 'vortex'`, записывает три строки в MinIO и выбирает две из них по дате.

## Запуск

Понадобятся Git с SSH-доступом к GitHub, Make и запущенный Docker с Buildx и Compose v2 с поддержкой `--wait`. Первая сборка компилирует нативную библиотеку Vortex и Java-модули Paimon.

```bash
git clone --recurse-submodules git@github.com:mai-diploma-kochkozharov/paimon-vortex-deploy.git
cd paimon-vortex-deploy
make compose-up
```

## Запись и чтение одной командой

В том же терминале запустите [sql/smoke.sql](sql/smoke.sql) один раз на чистом стенде.

```bash
./run-sql.sh sql/smoke.sql
```

Скрипт сам создаёт таблицу `vortex_smoke`, записывает три строки и выполняет `SELECT`. Вот последние две команды из файла.

```sql
INSERT INTO vortex_smoke VALUES
    (1, DATE '2026-04-25', 10),
    (2, DATE '2026-04-26', 20),
    (3, DATE '2026-04-26', 30);

SELECT user_id, amount
FROM vortex_smoke
WHERE event_day = DATE '2026-04-26'
ORDER BY user_id;
```

В терминале останутся две строки за 26 апреля. Строка с `user_id = 1` относится к 25 апреля и в выборку не попадает.

```text
+---------+--------+
| user_id | amount |
+---------+--------+
|       2 |     20 |
|       3 |     30 |
+---------+--------+
2 rows in set
```

В [панели Flink](http://localhost:8081) появятся два завершённых задания — запись и чтение.

## Где посмотреть файлы Vortex

1. После запуска `smoke.sql` откройте [MinIO Console](http://localhost:9001). Для локального стенда логин и пароль одинаковые — `minioadmin`.
2. В браузере объектов откройте бакет `warehouse` и перейдите в `paimon → demo4.db → vortex_smoke`.
3. Откройте `bucket-0` или `bucket-1`. В каждой папке лежит файл вида `data-…-0.vortex` с записями из примера.

## Как повторить только чтение

В терминале откройте SQL-клиент.

```bash
sh run-sql-client.sh
```

После приглашения `Flink SQL>` вставьте запрос с другой датой. Он вернёт одну строку — `user_id = 1`, `amount = 10`.

```sql
SET 'execution.runtime-mode' = 'batch';
SET 'sql-client.execution.result-mode' = 'tableau';

SELECT user_id, amount
FROM vortex_smoke
WHERE event_day = DATE '2026-04-25'
ORDER BY user_id;
```

Для выхода введите `QUIT;`.

## Остановка

Остановить стенд с сохранением данных можно командой `docker compose down`. Для повторного запуска с чистой таблицей выполните `make compose-down` перед `make compose-up`. **Это удалит все данные MinIO в томе этого стенда.**

[Код модуля](https://github.com/mai-diploma-kochkozharov/paimon/tree/vortex-on-1.4.0-rc1/paimon-vortex) · [Результаты нагрузочных тестов](https://github.com/mai-diploma-kochkozharov/paimon-benchmark-results#readme)
