WITH raw_airports AS (
    SELECT * FROM {{ source('raw_airstats', 'raw_airports')}} 
 )

SELECT 
ident,
type,
name,
latitude_deg,
longitude_deg,
continent,
iso_country,
iso_region,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
FROM raw_airports