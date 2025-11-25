{{ config(
    materialized='table',
    partition_by={
      "field": "pickup_datetime",
      "data_type": "timestamp",
      "granularity": "day"
    },
    cluster_by = ["vendor_id", "pickup_borough"]
) }}

SELECT
    -- Chaves e Identificadores
    vendor_id,
    
    -- Temporal
    pickup_datetime,
    dropoff_datetime,
    pickup_date,
    pickup_hour,
    pickup_dow,
    trip_duration_min,
    
    -- Espacial (Focando em nomes descritivos para o usuário final)
    pickup_borough,
    pickup_zone,
    pickup_service_zone,
    dropoff_borough,
    dropoff_zone,
    dropoff_service_zone,
    
    -- Métricas Operacionais
    passenger_count,
    trip_distance,
    speed_mph,
    
    -- Detalhamento Financeiro
    payment_type,
    fare_amount,
    extra,
    mta_tax,
    tip_amount,
    tolls_amount,
    imp_surcharge,
    airport_fee,
    total_amount,
    tip_pct,
    
    -- Contexto da Corrida
    rate_code,
    store_and_fwd_flag

FROM {{ ref('int_trips_enriched') }}
WHERE
    -- GOVERNANÇA: Filtros de Qualidade aplicados na camada de Apresentação (Mart)
    -- Isso garante que Dashboards e relatórios usem apenas dados "Certificados"
    NOT is_duration_outlier
    AND NOT is_distance_outlier
    AND NOT is_speed_outlier
    AND total_amount >= 0

