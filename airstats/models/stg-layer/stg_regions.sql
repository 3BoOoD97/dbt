WITH raw_regions AS(
    SELECT * FROM {{ source('raw_airstats', 'raw_regions') }}
)

SELECT
id,
code,
local_code,
name,
continent,
iso_country,
wikipedia_link,
keywords,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source

FROM raw_regions