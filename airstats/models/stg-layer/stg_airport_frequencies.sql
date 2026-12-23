WITH raw_airport_frequencies AS(
    SELECT * FROM {{ source('raw_airstats','raw_airport_frequencies') }}
)

SELECT 
id,
airport_ref,
airport_ident,
type,
description,
frequency_mhz,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
FROM raw_airport_frequencies