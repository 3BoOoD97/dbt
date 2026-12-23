WITH raw_countries AS (
    SELECT * FROM {{ source('raw_airstats','raw_countries')}}
)

SELECT
        id
        , code
        , name
        , continent
        , wikipedia_link
        , keywords
        , {{ load_date() }} AS load_date
        , '{{ var("record_source_ourairports") }}' AS record_source
    FROM raw_countries