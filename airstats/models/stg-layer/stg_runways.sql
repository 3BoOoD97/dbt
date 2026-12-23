
WITH raw_runways AS(
    SELECT * FROM {{ source('raw_airstats', 'raw_runways') }}
)
SELECT 
id AS runway_id,
airport_ident,
length_ft,
width_ft,
surface,
lighted,
closed,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
FROM raw_runways

