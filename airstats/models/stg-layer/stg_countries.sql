WITH raw_countries AS (
    SELECT * FROM {{ source('raw_airstats','raw_countries')}}
)

SELECT
id AS country_id,
UPPER(TRIM(CAST(code AS STRING))) AS country_code,
NULLIF(TRIM(name), '') AS country_name,
NULLIF(UPPER(TRIM(continent)), '') AS continent,
NULLIF(TRIM(wikipedia_link), '') AS wikipedia_link,
NULLIF(TRIM(keywords), '') AS keywords,
{{ load_date() }} AS load_date,
'{{ var("record_source_ourairports") }}' AS record_source
    FROM raw_countries