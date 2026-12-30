

WITH stg AS (
    SELECT
    ident,
    load_date,
    record_source
    FROM {{ ref('stg_airports')}}
    WHERE ident IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
    PARTITION By  ident
    order by load_date asc, record_source asc
    ) =1
),

src AS (
    SELECT 
    {{hash_key(['ident'])}} AS HK_airport_ID,
    stg.*
    FROM stg
)

SELECT * FROM src

{% if is_incremental() %}
 WHERE NOT EXISTS (
SELECT 1 FROM {{this}} as t
WHERE t.HK_airport_ID = src.HK_airport_ID
 )
{% endif %}