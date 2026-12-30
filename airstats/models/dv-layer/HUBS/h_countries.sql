

WITH stg AS (
    SELECT 
    country_code,
    load_date,
    record_source
    FROM {{ref('stg_countries')}}
    WHERE country_code IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY country_code
        ORDER BY load_date asc, record_source asc
    ) =1
),

 src AS (
    SELECT 
    {{hash_key(['country_code'])}} as HK_country_ID,
    stg.*
    FROM stg
)

SELECT * FROM src

{% if is_incremental() %}
WHERE NOT EXISTS(
SELECT 1 FROM {{this}} as t
WHERE t.HK_country_ID = src.HK_country_ID
)
{% endif %}

