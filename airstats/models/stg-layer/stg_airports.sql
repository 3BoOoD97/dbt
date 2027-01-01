WITH raw_airports AS (
    SELECT * FROM {{ source('raw_airstats', 'raw_airports')}} 
 )

SELECT 
id AS airport_id,
UPPER(TRIM(CAST(ident AS STRING))) AS ident,
UPPER(TRIM(CAST(type AS STRING))) AS airport_type,
NULLIF(TRIM(name), '') AS airport_name,
latitude_deg,
longitude_deg,
NULLIF(UPPER(TRIM(continent)), '') AS continent,
UPPER(TRIM(CAST(iso_country AS STRING))) AS iso_country,
UPPER(TRIM(CAST(iso_region AS STRING))) AS iso_region,
elevation_ft,
NULLIF(TRIM(municipality), '') AS municipality,
NULLIF(TRIM(scheduled_service), '') AS scheduled_service,
NULLIF(TRIM(icao_code), '') AS icao_code,
NULLIF(TRIM(iata_code), '') AS iata_code,
NULLIF(TRIM(gps_code), '') AS gps_code,
NULLIF(TRIM(local_code), '') AS local_code,
NULLIF(TRIM(home_link), '') AS home_link,
NULLIF(TRIM(wikipedia_link), '') AS wikipedia_link,
NULLIF(TRIM(keywords), '') AS keywords,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
FROM raw_airports