{{ config(tags=['staging', 'data_quality'], severity='warn') }}

-- Teste de coerência: total_amount deve ser igual à soma dos componentes
SELECT
    *
FROM {{ ref('stg_yellow_2017') }}
WHERE ABS(total_amount - (fare_amount + extra + mta_tax + tip_amount + tolls_amount + imp_surcharge + COALESCE(airport_fee, 0))) > 0.01