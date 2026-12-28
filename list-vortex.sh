#!/bin/sh
set -eu

# Use the MinIO client and credentials already present in the demo container.
docker exec minio sh -ec '
    export MC_HOST_demo="http://${MINIO_ROOT_USER}:${MINIO_ROOT_PASSWORD}@127.0.0.1:9000"
    table=warehouse/paimon/demo4.db/vortex_smoke
    objects=$(mc --no-color ls --recursive "demo/$table/")
    found=0
    while read -r date time zone size storage key; do
        case "$key" in
            bucket-*/data-*) ;;
            *) continue ;;
        esac
        found=1
        magic=$(mc cat --tail 4 "demo/$table/$key")
        printf "%7s  %s  s3://%s/%s\n" "$size" "$magic" "$table" "$key"
        if [ "$magic" != VTXF ]; then
            echo "Неожиданная сигнатура файла $key" >&2
            exit 1
        fi
    done <<LIST
$objects
LIST
    if [ "$found" = 0 ]; then
        echo "Нет файлов данных. Сначала выполните ./run-sql.sh sql/smoke.sql" >&2
        exit 1
    fi
'
