WITH raw_airport_frequencies AS(
    SELECT * FROM {{ source('raw_airstats','raw_airport_frequencies') }}
)

SELECT 
id AS frequency_id,
airport_ref,
UPPER(TRIM(CAST(airport_ident AS STRING))) AS airport_ident,
UPPER(TRIM(CAST(type AS STRING))) AS frequency_type,
NULLIF(UPPER(TRIM(description)), '') AS description,
frequency_mhz,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
FROM raw_airport_frequencies