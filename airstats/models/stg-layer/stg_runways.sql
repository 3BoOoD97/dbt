
WITH raw_runways AS(
    SELECT * FROM {{ source('raw_airstats', 'raw_runways') }}
)
SELECT 
id AS runway_id,
airport_ref,
UPPER(TRIM(CAST(airport_ident AS STRING))) AS airport_ident,
length_ft,
width_ft,
NULLIF(TRIM(surface), '') AS surface,
lighted,
closed,
NULLIF(UPPER(TRIM(le_ident)), '') AS le_ident,
le_latitude_deg,
le_longitude_deg,
le_elevation_ft,
le_heading_degT,
le_displaced_threshold_ft,
NULLIF(UPPER(TRIM(he_ident)), '') AS he_ident,
he_latitude_deg,
he_longitude_deg,
he_elevation_ft,
he_heading_degT,
he_displaced_threshold_ft,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
FROM raw_runways

