{{ config(materialized='table') }}

WITH base AS (
  SELECT
    pickup_date,
    vendor_id,
    fare_amount,
    total_amount,
    trip_distance,
    speed_mph,
    is_duration_outlier,
    is_speed_outlier,
    is_distance_outlier
  FROM {{ ref('int_trips_enriched') }}
  WHERE 
    is_duration_outlier = FALSE 
    AND is_speed_outlier = FALSE
    AND is_distance_outlier = FALSE
),

agg AS (
  SELECT
    EXTRACT(YEAR FROM pickup_date) AS year,
    EXTRACT(MONTH FROM pickup_date) AS month,
    vendor_id,
    CASE vendor_id
      WHEN 1 THEN 'Creative Mobile'
      WHEN 2 THEN 'Verifone'
      ELSE 'Other'
    END AS vendor_name,
    
    COUNT(*) AS total_trips,
    SUM(total_amount) AS gross_revenue,
    AVG(fare_amount) AS avg_ticket,
    AVG(speed_mph) AS avg_speed_mph,
    AVG(trip_distance) AS avg_distance_miles
  FROM base
  GROUP BY
    1, 2, 3, 4
),

with_market_share AS (
  SELECT
    *,
    -- Market Share (Volume de Corridas)
    SAFE_DIVIDE(
      total_trips,
      SUM(total_trips) OVER (PARTITION BY year, month)
    ) AS trips_market_share_pct,
    
    -- Market Share (Receita)
    SAFE_DIVIDE(
      gross_revenue,
      SUM(gross_revenue) OVER (PARTITION BY year, month)
    ) AS revenue_market_share_pct
  FROM agg
)

SELECT * FROM with_market_share
ORDER BY year, month, vendor_id