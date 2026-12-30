

WITH stg AS(
    SELECT 
    ident,
    iso_country,
    load_date,
    record_source
    FROM {{ ref('stg_airports')}}
    WHERE ident IS NOT NULL AND iso_country IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY ident, iso_country
        ORDER BY load_date ASC, record_source ASC
    ) =1
),

 src AS(
    SELECT
    {{hash_key(['iso_country','ident'])}} AS HK_L_air_count,
    {{hash_key(['iso_country'])}} AS HK_country_ID,
    {{hash_key(['ident'])}} AS HK_airport_ID,
    load_date,
    record_source
    FROM stg
)

SELECT * FROM src


{% if is_incremental() %}
WHERE NOT EXISTS(
SELECT 1 FROM {{this}} as t
WHERE t.HK_L_air_count = src.HK_L_air_count
)

{% endif %}