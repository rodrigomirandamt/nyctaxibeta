{{ config(materialized='table') }}

WITH base AS (
    SELECT
        -- IDs
        vendor_id,
        pickup_datetime,
        dropoff_datetime,
        pickup_location_id,
        dropoff_location_id,
        
        -- Métricas de Tempo e Distância
        TIMESTAMP_DIFF(dropoff_datetime, pickup_datetime, MINUTE) AS trip_duration_min,
        passenger_count,
        trip_distance,
        
        -- Informações Financeiras
        payment_type,
        fare_amount,
        extra,
        mta_tax,
        tip_amount,
        tolls_amount,
        imp_surcharge,
        airport_fee,
        total_amount,
        
        -- Flags e Códigos
        rate_code,
        store_and_fwd_flag,
        
        -- Datas Enriquecidas
        DATE(pickup_datetime) AS pickup_date,
        EXTRACT(HOUR FROM pickup_datetime) AS pickup_hour,
        FORMAT_TIMESTAMP('%A', pickup_datetime) AS pickup_dow,
        
        -- Métricas Calculadas
        SAFE_DIVIDE(tip_amount, NULLIF(fare_amount, 0)) AS tip_pct
    FROM {{ ref('stg_yellow_2017') }}
),

with_quality_flags AS (
    SELECT
        *,
        -- Flag: Duração suspeita (< 1 min ou > 3 horas)
        CASE 
            WHEN trip_duration_min < 1 OR trip_duration_min > 180 THEN TRUE 
            ELSE FALSE 
        END AS is_duration_outlier,
        
        -- Flag: Distância suspeita (0 ou > 100 milhas)
        CASE 
            WHEN trip_distance <= 0 OR trip_distance > 100 THEN TRUE 
            ELSE FALSE 
        END AS is_distance_outlier,
        
        -- Cálculo de Velocidade (Milhas por Hora)
        SAFE_DIVIDE(trip_distance, NULLIF(trip_duration_min, 0)) * 60 AS speed_mph
    FROM base
),

final AS (
    SELECT
        q.*,
        
        -- Flag: Velocidade suspeita (> 80 MPH)
        CASE 
            WHEN speed_mph > 80 THEN TRUE 
            ELSE FALSE 
        END AS is_speed_outlier,

        -- Enriquecimento de Zonas (Joins com Dimensão Intermediária)
        pz.borough AS pickup_borough,
        pz.zone AS pickup_zone,
        pz.service_zone AS pickup_service_zone,
        
        dz.borough AS dropoff_borough,
        dz.zone AS dropoff_zone,
        dz.service_zone AS dropoff_service_zone

    FROM with_quality_flags q
    LEFT JOIN {{ ref('int_geo_location') }} pz ON q.pickup_location_id = pz.location_id
    LEFT JOIN {{ ref('int_geo_location') }} dz ON q.dropoff_location_id = dz.location_id
)

SELECT * FROM final