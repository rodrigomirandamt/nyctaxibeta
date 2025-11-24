{{ config(materialized='table') }}

SELECT
    CAST(LocationID AS INT64) AS location_id,
    Borough AS borough,
    Zone AS zone,
    service_zone
FROM {{ ref('taxi_zone_lookup') }}
-- Limpeza básica se necessário (ex: remover IDs desconhecidos ou nulos)
WHERE LocationID IS NOT NULL

