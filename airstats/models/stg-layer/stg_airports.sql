WITH raw_airports AS (
    SELECT * FROM {{ source('raw_airstats', 'raw_airports')}} 
 )

SELECT 
UPPER(TRIM(CAST(ident AS STRING))) AS ident,
UPPER(TRIM(CAST(type AS STRING))) AS airport_type,
NULLIF(TRIM(name), '') AS airport_name,
latitude_deg,
longitude_deg,
NULLIF(UPPER(TRIM(continent)), '') AS continent,
UPPER(TRIM(CAST(iso_country AS STRING))) AS iso_country,
UPPER(TRIM(CAST(iso_region AS STRING))) AS iso_region,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
FROM raw_airports