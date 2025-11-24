{{ config(materialized='table') }}

SELECT
  -- limpeza técnica + padronização de tipos
  CAST(vendor_id AS INT64) AS vendor_id,
  pickup_datetime,
  dropoff_datetime,
  passenger_count,
  trip_distance,
  CAST(payment_type AS INT64) AS payment_type,
  fare_amount,
  extra,
  mta_tax,
  tip_amount,
  tolls_amount,
  imp_surcharge,
  airport_fee,
  total_amount,
  rate_code,
  store_and_fwd_flag,
  CAST(pickup_location_id AS INT64) AS pickup_location_id,
  CAST(dropoff_location_id AS INT64) AS dropoff_location_id
FROM {{ source('raw', 'raw_yellow_2017') }}
WHERE
  -- regras de qualidade
  trip_distance > 0
  AND fare_amount >= 0
  AND dropoff_datetime >= pickup_datetime
