{{ config(materialized='view') }}

SELECT
  -- limpeza técnica + padronização de tipos
  CAST(vendor_id AS INT64) AS vendor_id,
  pickup_datetime,
  dropoff_datetime,
  passenger_count,
  trip_distance,
  rate_code,
  store_and_fwd_flag,
  CAST(payment_type AS INT64) AS payment_type,
  fare_amount,
  extra,
  mta_tax,
  tip_amount,
  tolls_amount,
  imp_surcharge,
  airport_fee,
  total_amount,
  CAST(pickup_location_id AS INT64) AS pickup_location_id,
  CAST(dropoff_location_id AS INT64) AS dropoff_location_id,
  data_file_year,
  data_file_month
FROM {{ source('raw', 'raw_yellow_2017') }}
