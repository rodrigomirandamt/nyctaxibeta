{{ config(materialized='table') }}

WITH base AS (
  SELECT
    pickup_date,
    vendor_id,
    fare_amount,
    tip_amount,
    total_amount,
    trip_distance,
    trip_duration_min,
    speed_mph,
    -- Flags de qualidade para filtragem
    is_duration_outlier,
    is_speed_outlier,
    is_distance_outlier
  FROM {{ ref('int_trips_enriched') }}
  WHERE 
    -- Aplicando filtros rígidos de qualidade na camada Gold/Marts
    is_duration_outlier = FALSE 
    AND is_speed_outlier = FALSE
    AND is_distance_outlier = FALSE
)

SELECT
  EXTRACT(YEAR FROM pickup_date) AS year,
  EXTRACT(MONTH FROM pickup_date) AS month,
  
  -- Métricas de Volume
  COUNT(*) AS total_trips,
  COUNT(DISTINCT vendor_id) AS active_vendors,
  
  -- Métricas Financeiras
  SUM(total_amount) AS gross_revenue,
  SUM(fare_amount) AS total_fare_amount,
  SUM(tip_amount) AS total_tip_amount,
  AVG(fare_amount) AS avg_fare_amount,
  SAFE_DIVIDE(SUM(tip_amount), SUM(fare_amount)) * 100 AS avg_tip_pct,
  
  -- Métricas de Operação
  SUM(trip_distance) AS total_miles,
  AVG(trip_distance) AS avg_distance_miles,
  AVG(trip_duration_min) AS avg_duration_min,
  AVG(speed_mph) AS avg_speed_mph

FROM base
GROUP BY
  year,
  month
ORDER BY
  year,
  month